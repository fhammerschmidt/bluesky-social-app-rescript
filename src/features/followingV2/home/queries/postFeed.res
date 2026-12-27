module Types = V2PostFeedTypes
module Select = V2PostFeedSelection

type opts = {enabled?: bool, ignoreFilterFor?: string}
type result = ReactQuery.SelectedInfinite.selectedInfiniteResult<option<Types.data>>

type sliceOpts = {
  moderationOpts: ProfileModeration.options,
  ignoreFilterFor?: string,
  isDiscover?: bool,
}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => ReactQuery.fullQueryResult<PreferenceQueries.response> =
  "usePreferencesQuery"

@module("#/lib/constants") external discoverFeedUri: string = "DISCOVER_FEED_URI"
@module("#/state/queries") @scope("STALE") external staleInfinity: float = "INFINITY"
@module("#/logger") @scope("logger") external debug: string => unit = "debug"
type debugFetch = {feedDesc: string, cursor: option<string>}
@module("#/logger") @scope("logger") external debugFetch: (string, debugFetch) => unit = "debug"

external fillPages: array<Types.page> => array<QueryPagination.fillPage<FeedPostSelection.item>> =
  "%identity"

external paginationView: result => QueryPagination.query = "%identity"

let \"RQKEY" = Types.key

let minPosts = 30.

let usePostFeedQuery = (feedDesc, params: option<Types.params>, opts: option<opts>) => {
  let feedTuners = FeedTuners.useFeedTuners(feedDesc)
  let moderationOpts = ModerationOptions.useModerationOpts()
  let preferences = usePreferencesQuery()->ReactQuery.fullData
  let enabled =
    opts->Option.flatMap(opts => opts.enabled) !== Some(false) &&
    JsValue.isTruthy(moderationOpts) &&
    JsValue.isTruthy(preferences)
  let {fetchPage} = V2PostFeedApi.usePostFeedFetcher(feedDesc)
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
    queryKey: Types.key(feedDesc, params),
    queryFn: ({pageParam}) => {
      debugFetch(
        "usePostFeedQuery",
        {feedDesc, cursor: pageParam->Option.map((param: Types.pageParam) => param.cursor)},
      )
      fetchPage(pageParam, None)
    },
    initialPageParam: None,
    getNextPageParam: (last: Types.rawPage) =>
      switch last.cursor {
      | Some(cursor) if JsValue.isTruthy(cursor) =>
        Some(({cursor, source: ?last.source}: Types.pageParam))
      | _ => None
      },
    select,
  })
  let data = query->ReactQuery.SelectedInfinite.selectedInfiniteData->Option.flatMap(value => value)
  let itemCount = Select.itemCount(data)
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

let toFeedPostSlice = (slice, {moderationOpts, ?ignoreFilterFor, ?isDiscover}: sliceOpts) =>
  FeedPostSelection.toFeedPostSlice(
    slice,
    Some(moderationOpts),
    ignoreFilterFor,
    isDiscover->Option.getOr(false),
  )

let hasUnseenPosts = (page: option<Types.page>, feed) =>
  switch page {
  | Some(page) => FeedTuner.tune(page.tuner, feed, true)->Array.length > 0
  | None => false
  }

let pollLatest = async (page: option<Types.page>, api) =>
  switch page {
  | None => Some(false)
  | Some(_) if NativeApi.AppState.currentState !== Nullable.make(#active) => None
  | Some(page) =>
    debug("usePostFeedQuery: pollLatest")
    switch await Types.peekLatest(api, {source: page.source}) {
    | Some(post) if JsValue.isTruthy(post) =>
      Some(FeedTuner.tune(page.tuner, [post], true)->Array.length > 0)
    | _ => Some(false)
    }
  }

let usePostFeedFetcher = V2PostFeedApi.usePostFeedFetcher
let usePostFeedRefresh = V2PostFeedLifecycle.usePostFeedRefresh
let usePostFeedGapFill = V2PostFeedLifecycle.usePostFeedGapFill
let usePostFeedSettle = V2PostFeedLifecycle.usePostFeedSettle
let usePostFeedPrepend = V2PostFeedPrepend.usePostFeedPrepend
let \"PROCESS_STARTED_AT" = V2PostFeedCache.processStartedAt
let gapBelow = V2PostFeedCache.gapBelow
let findGaps = V2PostFeedCache.findGaps
