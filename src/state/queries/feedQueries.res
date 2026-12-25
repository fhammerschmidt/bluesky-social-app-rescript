let knownAuthedOnlyFeeds = [
  "at://did:plc:z72i7hdynmk6r22z27h6tvur/app.bsky.feed.generator/with-friends", // popular with friends, by bsky.app
  "at://did:plc:tenurhgjptubkk5zf5qhi3og/app.bsky.feed.generator/mutuals", // mutuals, by skyfeed
  "at://did:plc:tenurhgjptubkk5zf5qhi3og/app.bsky.feed.generator/only-posts", // only posts, by skyfeed
  "at://did:plc:wzsilnxf24ehtmmc3gssy5bu/app.bsky.feed.generator/mentions", // mentions, by flicknow
  "at://did:plc:q6gjnaw2blty4crticxkmujt/app.bsky.feed.generator/bangers", // my bangers, by jaz
  "at://did:plc:z72i7hdynmk6r22z27h6tvur/app.bsky.feed.generator/mutuals", // mutuals, by bluesky
  "at://did:plc:q6gjnaw2blty4crticxkmujt/app.bsky.feed.generator/my-followers", // followers, by jaz
  "at://did:plc:vpkhqolt662uhesyj6nxm7ys/app.bsky.feed.generator/followpics", // the gram, by why
]

let \"KNOWN_AUTHED_ONLY_FEEDS" = knownAuthedOnlyFeeds

// Generic typed query shapes belong in bindings. App query options/lexicons remain here.
type popularPage
@get external pageFeeds: popularPage => array<RescriptAtproto.FeedView.t> = "feeds"
@get external pageCursor: popularPage => option<string> = "cursor"
external pageFields: popularPage => dict<unknown> = "%identity"
external pageFromFields: dict<unknown> => popularPage = "%identity"

external infiniteFields: Bindings.ReactQuery.infiniteData<popularPage> => dict<unknown> =
  "%identity"

external infiniteFromFields: dict<unknown> => Bindings.ReactQuery.infiniteData<popularPage> =
  "%identity"

let filterPages = (data, predicate) =>
  infiniteFromFields(
    dict{
      ...infiniteFields(data),
      "pages": Bindings.JsValue.toUnknown(
        data
        ->Bindings.ReactQuery.infinitePages
        ->Array.map(page =>
          pageFromFields(
            dict{
              ...pageFields(page),
              "feeds": Bindings.JsValue.toUnknown(pageFeeds(page)->Array.filter(predicate)),
            },
          )
        ),
      ),
    },
  )

type sessionInfo = {hasSession: bool}
@module("#/state/session") external useSession: unit => sessionInfo = "useSession"

@module("#/state/session")
external useAppviewClient: unit => RescriptAtproto.Client.t = "useAppviewClient"

type preferences
type preferencesQuery = {data: Nullable.t<preferences>, isLoading: bool}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => preferencesQuery = "usePreferencesQuery"

@get
external savedFeeds: preferences => Nullable.t<array<RescriptAtproto.SavedFeed.t>> = "savedFeeds"

let preferenceFeeds = preferences =>
  switch preferences {
  | Nullable.Value(prefs) => savedFeeds(prefs)
  | _ => Nullable.undefined
  }

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => Nullable.t<Bindings.ProfileModeration.options> =
  "useModerationOpts"

type options = {limit?: float, enabled?: bool}

let createGetPopularFeedsQueryKey = (options: Nullable.t<options>) => (
  "getPopularFeeds",
  switch Nullable.toOption(options) {
  | Some(options) => options.limit
  | None => None
  },
)

type popularParams = {limit: float, cursor: option<string>, query?: string}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getPopularFeedGenerators: RescriptAtproto.Client.method<popularParams, popularPage> =
  "getPopularFeedGenerators"

type selectArgs = {
  hasSession: bool,
  savedFeeds: array<RescriptAtproto.SavedFeed.t>,
  moderationOpts: Nullable.t<Bindings.ProfileModeration.options>,
}

let useGetPopularFeedsQuery = (options: Nullable.t<options>) => {
  let {hasSession} = useSession()
  let client = useAppviewClient()
  let limit = switch options->Nullable.toOption->Option.flatMap(o => o.limit) {
  | Some(limit) if Bindings.JsValue.isTruthy(limit) => limit
  | _ => 10.0
  }
  let {data: preferences} = usePreferencesQuery()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let moderationOpts = useModerationOpts()
  let rawSavedFeeds = preferenceFeeds(preferences)
  let selectArgs = React.useMemo3(() => {
    hasSession,
    savedFeeds: rawSavedFeeds->Nullable.toOption->Option.getOr([]),
    moderationOpts,
  }, (hasSession, rawSavedFeeds, moderationOpts))
  let lastPageCountRef = React.useRef(0)
  let select = React.useCallback1(data =>
    filterPages(data, feed => {
      let {savedFeeds, hasSession, moderationOpts} = selectArgs
      let uri = RescriptAtproto.FeedView.uri(feed)
      if !hasSession && knownAuthedOnlyFeeds->Array.includes(uri) {
        false
      } else {
        let alreadySaved =
          savedFeeds->Array.find(f => RescriptAtproto.SavedFeed.value(f) == uri)->Option.isSome
        let decision = Bindings.ProfileModeration.moderateFeedGenerator(feed, moderationOpts)
        !alreadySaved &&
        !(decision->Bindings.ProfileModeration.ui("contentList")->Bindings.ProfileModeration.filter)
      }
    })
  , [selectArgs])
  let query = Bindings.ReactQuery.useInfiniteQuery({
    enabled: Bindings.JsValue.isTruthy(moderationOpts) &&
    options->Nullable.toOption->Option.flatMap(o => o.enabled) != Some(false),
    queryKey: createGetPopularFeedsQueryKey(options),
    queryFn: async ({pageParam}) => {
      let data = await client->RescriptAtproto.Client.call(
        getPopularFeedGenerators,
        {limit, cursor: pageParam},
      )
      pageFeeds(data)->Array.forEach(feed =>
        FeedSourceInfo.precacheFeed(queryClient, FeedSourceInfo.hydrateFeedGenerator(feed))
      )
      data
    },
    initialPageParam: None,
    getNextPageParam: pageCursor,
    select,
  })
  React.useEffect2(() => {
    if (
      !Bindings.ReactQuery.infiniteIsFetching(query) &&
      Bindings.ReactQuery.infiniteHasNextPage(query)
    ) {
      let pages =
        Bindings.ReactQuery.infiniteData(query)->Option.map(Bindings.ReactQuery.infinitePages)
      let pageCount = pages->Option.map(Array.length)->Option.getOr(0)
      if lastPageCountRef.current == 0 || lastPageCountRef.current != pageCount {
        let count =
          pages
          ->Option.getOr([])
          ->Array.reduce(0.0, (sum, page) => sum + pageFeeds(page)->Array.length->Int.toFloat)
        if count < limit && pageCount < 6 {
          query->Bindings.ReactQuery.fetchNextPage->ignore
          lastPageCountRef.current = pageCount
        }
      }
    }
    None
  }, (query, limit))
  query
}

type searchPopularParams = {limit: float, query: string}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external searchPopularFeedGenerators: RescriptAtproto.Client.method<
  searchPopularParams,
  popularPage,
> = "getPopularFeedGenerators"

let useSearchPopularFeedsMutation = () => {
  let client = useAppviewClient()
  let moderationOpts = useModerationOpts()
  Bindings.ReactQuery.useMutationWithVariables({
    mutationFn: async query => {
      let data = await client->RescriptAtproto.Client.call(
        searchPopularFeedGenerators,
        {limit: 10.0, query},
      )
      if Bindings.JsValue.isTruthy(moderationOpts) {
        pageFeeds(data)->Array.filter(feed =>
          !(
            Bindings.ProfileModeration.moderateFeedGenerator(feed, moderationOpts)
            ->Bindings.ProfileModeration.ui("contentMedia")
            ->Bindings.ProfileModeration.blur
          )
        )
      } else {
        pageFeeds(data)
      }
    },
  })
}

let createPopularFeedsSearchQueryKey = query => ["popularFeedsSearch", query]
type popularSearch = {query: string, enabled?: bool}
@get @return(nullable) external enabled: popularSearch => option<bool> = "enabled"
type popularSearchPageParams = {limit: float, query: string, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getSearchPage: RescriptAtproto.Client.method<popularSearchPageParams, popularPage> =
  "getPopularFeedGenerators"

let usePopularFeedsSearch = (props: popularSearch) => {
  let query = props.query
  let client = useAppviewClient()
  let moderationOpts = useModerationOpts()
  let enabled = enabled(props)->Option.getOr(Bindings.JsValue.isTruthy(moderationOpts))
  Bindings.ReactQuery.useInfiniteQuery({
    enabled,
    queryKey: createPopularFeedsSearchQueryKey(query),
    queryFn: async ({pageParam}) =>
      await client->RescriptAtproto.Client.call(
        getSearchPage,
        {limit: 15.0, query, cursor: pageParam},
      ),
    initialPageParam: None,
    getNextPageParam: pageCursor,
    placeholderData: Bindings.ReactQuery.keepPreviousData,
    select: data =>
      filterPages(data, feed =>
        !(
          Bindings.ProfileModeration.moderateFeedGenerator(feed, moderationOpts)
          ->Bindings.ProfileModeration.ui("contentMedia")
          ->Bindings.ProfileModeration.blur
        )
      ),
  })
}

// The original pinned and saved feed entries retain open SDK records.
type savedFeedSourceInfo = {
  displayName: string,
  uri: string,
  feedDescriptor: string,
  savedFeed: RescriptAtproto.SavedFeed.t,
}

external sourceFields: FeedSourceInfo.t => dict<unknown> = "%identity"
external pinnedSourceFromFields: dict<unknown> => savedFeedSourceInfo = "%identity"

let pinnedSource = (info, savedFeed) =>
  pinnedSourceFromFields(
    dict{
      ...sourceFields(info),
      "savedFeed": Bindings.JsValue.toUnknown(savedFeed),
    },
  )

type placeholder = {
  @as("type") kind: [#feed],
  displayName: string,
  uri: string,
  feedDescriptor: string,
  route: FeedSourceInfo.route,
  cid: string,
  avatar: string,
  description: Bindings.RichText.t,
  creatorDid: string,
  creatorHandle: string,
  likeCount: int,
  likeUri: string,
  savedFeed: RescriptAtproto.SavedFeed.t,
  contentMode: unit,
}

external placeholderToSource: placeholder => savedFeedSourceInfo = "%identity"
@module("#/lib/constants") external discoverFeedUri: string = "DISCOVER_FEED_URI"
@module("#/lib/constants") external discoverSavedFeed: dict<unknown> = "DISCOVER_SAVED_FEED"
// The constant is the same known feed configuration, with the original id added.
external savedFeedWithId: dict<unknown> => RescriptAtproto.SavedFeed.t = "%identity"

let emptySource = (displayName, uri, feedDescriptor, savedFeed) =>
  placeholderToSource({
    kind: #feed,
    displayName,
    uri,
    feedDescriptor,
    route: {href: "/", name: "Home", params: dict{}},
    cid: "",
    avatar: "",
    description: Bindings.RichText.makeText({text: ""}),
    creatorDid: "",
    creatorHandle: "",
    likeCount: 0,
    likeUri: "",
    savedFeed,
    contentMode: (),
  })

let discoverStub = emptySource(
  "Discover",
  discoverFeedUri,
  `feedgen|${discoverFeedUri}`,
  savedFeedWithId(
    dict{
      "id": Bindings.JsValue.toUnknown("pwi-discover"),
      ...discoverSavedFeed,
    },
  ),
)

let \"FEED_INFO_RQKEY_ROOT" = "feed-info"
type pinnedQueryArgs = {kind: [#pinned | #saved], feedUris: array<string>}
type persisted = {persistedVersion: int}

@module("#/state/queries/util")
external createQueryKey: (
  string,
  pinnedQueryArgs,
  persisted,
) => (string, pinnedQueryArgs, persisted) = "createQueryKey"

let createPinnedFeedInfosQueryKey = (kind, feedUris) =>
  createQueryKey(\"FEED_INFO_RQKEY_ROOT", {kind, feedUris}, {persistedVersion: 1})

@module("#/state/queries") @scope("GCTIME") external gcInfinity: float = "INFINITY"
@module("#/state/queries") @scope(("STALE", "MINUTES")) external fifteenMinutes: float = "FIFTEEN"
type feedGeneratorsParams = {feeds: array<string>}
type feedGeneratorsResult = {feeds: array<RescriptAtproto.FeedView.t>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getFeedGenerators: RescriptAtproto.Client.method<
  feedGeneratorsParams,
  feedGeneratorsResult,
> = "getFeedGenerators"

let usePinnedFeedsInfos = () => {
  let {hasSession} = useSession()
  let client = useAppviewClient()
  let {data: preferences, isLoading: isLoadingPrefs} = usePreferencesQuery()
  let pinnedItems =
    preferenceFeeds(preferences)
    ->Nullable.toOption
    ->Option.getOr([])
    ->Array.filter(RescriptAtproto.SavedFeed.pinned)
  Bindings.ReactQuery.useStoredQuery({
    queryKey: createPinnedFeedInfosQueryKey(
      #pinned,
      pinnedItems->Array.map(RescriptAtproto.SavedFeed.value),
    ),
    gcTime: gcInfinity,
    staleTime: fifteenMinutes,
    enabled: !isLoadingPrefs,
    queryFn: async () => {
      if !hasSession {
        [discoverStub]
      } else {
        let resolved = Map.make()
        let pinnedFeeds =
          pinnedItems->Array.filter(feed => RescriptAtproto.SavedFeed.kind(feed) == "feed")
        let feedsPromise = if pinnedFeeds->Array.length > 0 {
          client
          ->RescriptAtproto.Client.call(
            getFeedGenerators,
            {feeds: pinnedFeeds->Array.map(RescriptAtproto.SavedFeed.value)},
          )
          ->Bindings.JsPromise.thenDo(data =>
            data.feeds->Array.forEach(feed =>
              resolved->Map.set(
                RescriptAtproto.FeedView.uri(feed),
                FeedSourceInfo.hydrateFeedGenerator(feed),
              )
            )
          )
        } else {
          Promise.resolve()
        }
        let listsPromises =
          pinnedItems
          ->Array.filter(feed => RescriptAtproto.SavedFeed.kind(feed) == "list")
          ->Array.map(list =>
            client
            ->RescriptAtproto.Client.call(
              FeedSourceInfo.getList,
              {list: RescriptAtproto.SavedFeed.value(list), limit: 1},
            )
            ->Bindings.JsPromise.thenDo(({list}) =>
              resolved->Map.set(
                RescriptAtproto.Graph.listUri(list),
                FeedSourceInfo.hydrateList(list),
              )
            )
          )
        // Fail the whole query if feeds fail; tolerate individual list failures.
        await feedsPromise
        let _ = await Bindings.JsPromise.allSettled(listsPromises)
        pinnedItems->Array.filterMap(item =>
          switch resolved->Map.get(RescriptAtproto.SavedFeed.value(item)) {
          | Some(info) => Some(pinnedSource(info, item))
          | None if RescriptAtproto.SavedFeed.kind(item) == "timeline" =>
            Some(emptySource("Following", RescriptAtproto.SavedFeed.value(item), "following", item))
          | None => None
          }
        )
      }
    },
  })
}

@tag("type")
type savedFeedItem =
  | @as("feed") Feed({config: RescriptAtproto.SavedFeed.t, view: RescriptAtproto.FeedView.t})
  | @as("list") List({config: RescriptAtproto.SavedFeed.t, view: RescriptAtproto.Graph.listView})
  | @as("timeline") Timeline({config: RescriptAtproto.SavedFeed.t, view: unit})

type savedResult = {count: int, feeds: array<savedFeedItem>}

let useSavedFeeds = () => {
  let client = useAppviewClient()
  let {data: preferences, isLoading: isLoadingPrefs} = usePreferencesQuery()
  let savedItems = preferenceFeeds(preferences)->Nullable.toOption->Option.getOr([])
  let queryClient = Bindings.ReactQuery.useQueryClient()
  Bindings.ReactQuery.useStoredQuery({
    queryKey: createPinnedFeedInfosQueryKey(
      #saved,
      savedItems->Array.map(RescriptAtproto.SavedFeed.value),
    ),
    gcTime: gcInfinity,
    staleTime: FeedSourceInfo.infinity,
    enabled: !isLoadingPrefs,
    placeholderData: previousData =>
      previousData->Nullable.toOption->Option.getOr({count: savedItems->Array.length, feeds: []}),
    queryFn: async () => {
      let resolvedFeeds = Map.make()
      let resolvedLists = Map.make()
      let savedFeeds =
        savedItems->Array.filter(feed => RescriptAtproto.SavedFeed.kind(feed) == "feed")
      let savedLists =
        savedItems->Array.filter(feed => RescriptAtproto.SavedFeed.kind(feed) == "list")
      let feedsPromise = if savedFeeds->Array.length > 0 {
        client
        ->RescriptAtproto.Client.call(
          getFeedGenerators,
          {feeds: savedFeeds->Array.map(RescriptAtproto.SavedFeed.value)},
        )
        ->Bindings.JsPromise.thenDo(data =>
          data.feeds->Array.forEach(feed =>
            resolvedFeeds->Map.set(RescriptAtproto.FeedView.uri(feed), feed)
          )
        )
      } else {
        Promise.resolve()
      }
      let listsPromises = savedLists->Array.map(list =>
        client
        ->RescriptAtproto.Client.call(
          FeedSourceInfo.getList,
          {list: RescriptAtproto.SavedFeed.value(list), limit: 1},
        )
        ->Bindings.JsPromise.thenDo(({list}) =>
          resolvedLists->Map.set(RescriptAtproto.Graph.listUri(list), list)
        )
      )
      let _ = await Bindings.JsPromise.allSettled([feedsPromise, ...listsPromises])
      resolvedFeeds->Map.forEach(feed =>
        FeedSourceInfo.precacheFeed(queryClient, FeedSourceInfo.hydrateFeedGenerator(feed))
      )
      resolvedLists->Map.forEach(list => FeedSourceInfo.precacheList(queryClient, list))
      let feeds = savedItems->Array.filterMap(item =>
        switch RescriptAtproto.SavedFeed.kind(item) {
        | "timeline" => Some(Timeline({config: item, view: ()}))
        | "feed" =>
          resolvedFeeds
          ->Map.get(RescriptAtproto.SavedFeed.value(item))
          ->Option.map(feed => Feed({config: item, view: feed}))
        | "list" =>
          resolvedLists
          ->Map.get(RescriptAtproto.SavedFeed.value(item))
          ->Option.map(list => List({config: item, view: list}))
        | _ => None
        }
      )
      {count: feeds->Array.length, feeds}
    },
  })
}

let useFeedInfo = (feedUri: option<string>) => {
  let client = useAppviewClient()
  Bindings.ReactQuery.useStaleQuery({
    staleTime: FeedSourceInfo.infinity,
    queryKey: ("feedInfo", feedUri),
    queryFn: async () =>
      switch feedUri {
      | Some(uri) if Bindings.JsValue.isTruthy(uri) =>
        let {view} = await client->RescriptAtproto.Client.call(
          FeedSourceInfo.getFeedGenerator,
          {feed: uri},
        )
        Nullable.make(FeedSourceInfo.hydrateFeedGenerator(view))
      | _ => Nullable.null
      },
  })
}

let isFeedSourceFeedInfo = FeedSourceInfo.isFeedSourceFeedInfo
let feedSourceInfoQueryKey = FeedSourceInfo.feedSourceInfoQueryKey
let hydrateFeedGenerator = FeedSourceInfo.hydrateFeedGenerator
let hydrateList = FeedSourceInfo.hydrateList
let getFeedTypeFromUri = FeedSourceInfo.getFeedTypeFromUri
let getAvatarTypeFromUri = FeedSourceInfo.getAvatarTypeFromUri
let useFeedSourceInfoQuery = FeedSourceInfo.useFeedSourceInfoQuery
let precacheList = FeedSourceInfo.precacheList
let precacheFeedFromGeneratorView = FeedSourceInfo.precacheFeedFromGeneratorView
