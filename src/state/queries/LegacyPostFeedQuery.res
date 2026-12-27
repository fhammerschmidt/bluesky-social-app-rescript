module Types = LegacyPostFeedTypes
module Select = LegacyPostFeedSelect

type opts = {enabled?: bool, ignoreFilterFor?: string}
type result = ReactQuery.SelectedInfinite.selectedInfiniteResult<Types.data>

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => ReactQuery.fullQueryResult<PreferenceQueries.response> =
  "usePreferencesQuery"

@module("#/lib/constants") external discoverFeedUri: string = "DISCOVER_FEED_URI"
@module("#/state/queries") @scope("STALE") external staleInfinity: float = "INFINITY"

@module("#/state/queries/preferences/const")
external loggedOutPreferences: PreferenceQueries.response = "DEFAULT_LOGGED_OUT_PREFERENCES"

@module("#/logger") @scope("logger") external debug: string => unit = "debug"
type debugFetch = {feedDesc: string, cursor: option<string>}
@module("#/logger") @scope("logger") external debugFetch: (string, debugFetch) => unit = "debug"

// Both views are structural projections of the actual preference/cache
// object; no copying, coercion of values or new representation.
external interestsView: PreferenceQueries.response => FeedRequestHeaders.preferences = "%identity"

external fillPages: array<Types.page> => array<QueryPagination.fillPage<FeedPostSelection.item>> =
  "%identity"

external paginationView: result => QueryPagination.query = "%identity"

let \"RQKEY_ROOT" = LegacyPostFeedCache.root
let \"RQKEY" = LegacyPostFeedCache.key

let minPosts = 30.

let usePostFeedQuery = (feedDesc, params: option<Types.params>, opts: option<opts>) => {
  let feedTuners = FeedTuners.useFeedTuners(feedDesc)
  let moderationOpts = ModerationOptions.useModerationOpts()
  let preferences = usePreferencesQuery()->ReactQuery.fullData
  // Wait for moderation/age-assurance preferences even on a cached feed.
  let enabled =
    opts->Option.flatMap(opts => opts.enabled) !== Some(false) &&
    JsValue.isTruthy(moderationOpts) &&
    JsValue.isTruthy(preferences)
  let userInterests = FeedRequestHeaders.aggregateUserInterests(
    preferences->Option.map(interestsView),
  )
  let followingPinnedIndex =
    preferences
    ->Option.map(interestsView)
    ->Option.flatMap(FeedRequestHeaders.savedFeeds)
    ->Option.map(feeds =>
      feeds->Array.findIndex(feed =>
        RescriptAtproto.SavedFeed.pinned(feed) &&
        RescriptAtproto.SavedFeed.value(feed) === "following"
      )
    )
    ->Option.getOr(-1)
  let fallback = followingPinnedIndex === 0
  let {hasSession} = SessionAccount.useSession()
  let client = ListQueryContext.useAppviewClient()
  let lastRun = React.useRef(None)
  let isDiscover = feedDesc->String.includes(discoverFeedUri)
  let ignoreFilterFor = opts->Option.flatMap(opts => opts.ignoreFilterFor)
  let selectArgs = React.useMemo4(() => {
    FeedPostSelection.feedTuners,
    moderationOpts,
    ignoreFilterFor,
    isDiscover,
  }, (feedTuners, moderationOpts, ignoreFilterFor, isDiscover))
  let select = React.useCallback1(data => Select.select(lastRun, selectArgs, data), [selectArgs])

  let query = ReactQuery.SelectedInfinite.useSelectedInfiniteQuery({
    enabled,
    staleTime: staleInfinity,
    queryKey: LegacyPostFeedCache.key(feedDesc, params),
    queryFn: async ({pageParam}) => {
      debugFetch(
        "usePostFeedQuery",
        {feedDesc, cursor: pageParam->Option.map(param => param.Types.cursor)},
      )
      let (api, cursor) = switch pageParam {
      | Some(page) => (page.api, Some(page.cursor))
      | None => (
          LegacyPostFeedApi.create(
            feedDesc,
            params->Option.getOr({}),
            feedTuners,
            Some(userInterests),
            client,
            fallback,
          ),
          None,
        )
      }
      let response = await Types.fetch(api, {cursor, limit: minPosts})
      if !hasSession {
        FeedPostSelection.assertModeration(
          response.feed,
          switch preferences {
          | Some(p) if JsValue.isTruthy(p.moderationPrefs) => p.moderationPrefs
          | _ => loggedOutPreferences.moderationPrefs
          },
        )
      }

      (
        {
          Types.api,
          cursor: response.cursor,
          feed: response.feed,
          fetchedAt: Date.now(),
        }: Types.unselectedPage
      )
    },
    initialPageParam: None,
    getNextPageParam: (last: Types.unselectedPage) =>
      switch last.cursor {
      | Some(cursor) if JsValue.isTruthy(cursor) => Some({Types.api: last.api, cursor})
      | _ => None
      },
    select,
  })
  let data = query->ReactQuery.SelectedInfinite.selectedInfiniteData
  let itemCount = Select.itemCount(data)
  // Replies-only profiles can be sparse despite server filtering. Other feeds
  // retain their pagination behavior under moderation.
  let isPageFillLimited =
    feedDesc->String.startsWith("author|") &&
    feedDesc->String.endsWith("|posts_and_replies_only") &&
    QueryPagination.hasReachedPageFillLimit(
      data->Option.map(data => fillPages(data.pages)),
      minPosts,
    )
  let paginatedQuery = ObjectSpread.copyUpdate(query, () =>
    {
      "isPageFillLimited": isPageFillLimited,
      "hasNextPage": ReactQuery.SelectedInfinite.selectedHasNextPage(query) && !isPageFillLimited,
      "fetchNextPage": options =>
        if isPageFillLimited {
          Promise.resolve(query)
        } else {
          switch options {
          | Some(options) => ReactQuery.SelectedInfinite.fetchSelectedNextPage(query, options)
          | None => ReactQuery.SelectedInfinite.fetchSelectedNextPageDefault(query)
          }
        },
    }
  )
  QueryPagination.useAutoPagination(paginationView(paginatedQuery), itemCount, minPosts)
  paginatedQuery
}

let pollLatest = async (page: option<Types.page>) =>
  switch page {
  | None => Some(false)
  | Some(_) if NativeApi.AppState.currentState !== Nullable.make(#active) => None
  | Some(page) =>
    debug("usePostFeedQuery: pollLatest")
    switch await Types.peekLatest(page.api) {
    | Some(post) if JsValue.isTruthy(post) =>
      Some(FeedTuner.tune(page.tuner, [post], true)->Array.get(0)->Option.isSome)
    | _ => Some(false)
    }
  }

let hasRoot = query =>
  JsArray.getNullable(ReactQuery.queryKey(query), 0) ===
    Nullable.make(JsValue.toUnknown(LegacyPostFeedCache.root))

let resetPostsFeedQueries = (queryClient, timeout: option<float>) => {
  Timer.setTimeout(
    () => ReactQuery.resetMatching(queryClient, {predicate: hasRoot})->ignore,
    timeout->Option.getOr(0.),
  )->ignore
}

@send external includes: (unknown, string) => bool = "includes"

let resetProfilePostsQueries = (queryClient, did, timeout: option<float>) => {
  Timer.setTimeout(() =>
    ReactQuery.resetMatching(
      queryClient,
      {
        predicate: query =>
          hasRoot(query) &&
          switch JsArray.getNullable(ReactQuery.queryKey(query), 1) {
          | Nullable.Value(descriptor) => includes(descriptor, did)
          | _ => false
          },
      },
    )->ignore
  , timeout->Option.getOr(0.))->ignore
}

let isFeedPostSlice = LegacyPostFeedCache.isFeedPostSlice
let findAllPostsInQueryData = LegacyPostFeedCache.findAllPostsInQueryData
let findAllProfilesInQueryData = LegacyPostFeedCache.findAllProfilesInQueryData
let findPostNumberingInQueryData = LegacyPostFeedCache.findPostNumberingInQueryData
