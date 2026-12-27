module Style = NativeStyle

type listRef = ProfileSectionUi.listRef
type rowInfo = {item: PostFeedRows.row, index: float}
@unboxed type desktopHeight = Fixed(bool) | Offset(float)
type anchor = {minIndexForVisible: float}

module List = {
  type props = {
    testID?: string,
    ref?: listRef,
    data: array<PostFeedRows.row>,
    keyExtractor: PostFeedRows.row => string,
    renderItem: rowInfo => React.element,
    @as("ListFooterComponent") footer: unit => React.element,
    @as("ListHeaderComponent") header?: unit => React.element,
    refreshing: bool,
    onRefresh: unit => unit,
    headerOffset: float,
    progressViewOffset?: float,
    contentContainerStyle: Style.t,
    onScrolledDownChange: bool => unit,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    removeClippedSubviews: bool,
    extraData?: dict<unknown>,
    desktopFixedHeight: desktopHeight,
    initialNumToRender: float,
    windowSize: float,
    maxToRenderPerBatch: float,
    updateCellsBatchingPeriod: float,
    onItemSeen: PostFeedRows.row => unit,
    maintainVisibleContentPosition?: anchor,
    onLayout?: NativeEvents.layoutEvent => unit,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

@module("#/lib/hooks/useInitialNumToRender")
external useInitialNumToRender: unit => float = "useInitialNumToRender"

@module("#/lib/hooks/useBottomBarOffset")
external useBottomBarOffset: unit => float = "useBottomBarOffset"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

@module("#/state/events")
external listenPostCreated: (unit => unit) => unit => unit = "listenPostCreated"

@module("#/lib/constants") external discoverFeedUri: string = "DISCOVER_FEED_URI"
@module("#/state/queries") @scope(("STALE", "SECONDS")) external checkLatestAfter: float = "THIRTY"
@get external trendingDiscoverFeature: PostUi.features => unknown = "TrendingDiscoverValues"

@send
external trendingIndices: (
  PostUi.features,
  unknown,
  PostFeedRows.trendingIndices,
) => PostFeedRows.trendingIndices = "getValue"

let useTrendingIndices = (analytics: PostUi.analytics) => {
  let features = PostUi.features(analytics)
  trendingIndices(
    features,
    trendingDiscoverFeature(features),
    {topics: 5., accounts: 15., videos: 30.},
  )
}

type logDetails = {message: JsPromise.reason}
type pollLog = {feed: string, message: string}
@module("#/logger") @scope("logger") external logError: (string, logDetails) => unit = "error"
@module("#/logger") @scope("logger") external logWarn: (string, pollLog) => unit = "warn"
@module("#/lib/strings/errors") external isNetworkError: JsPromise.reason => bool = "isNetworkError"

let feedParts = feed => {
  let parts = String.split(feed, "|")
  (parts->Array.getUnsafe(0), parts->Array.get(1), parts->Array.get(2))
}

let authorFilter = feedTab =>
  switch feedTab {
  | Some("posts_with_replies") => Some(#posts_with_replies)
  | Some("posts_and_replies_only") => Some(#posts_and_replies_only)
  | Some("posts_no_replies") => Some(#posts_no_replies)
  | Some("posts_and_author_threads") => Some(#posts_and_author_threads)
  | Some("posts_with_media") => Some(#posts_with_media)
  | Some("posts_with_video") => Some(#posts_with_video)
  | _ => None
  }

let useAppForegroundPoll = (pollInterval, checkForNew) => React.useEffect2(() => {
    let subscription = NativeApi.AppState.addChangeListener(next =>
      if next === #active {
        checkForNew()->ignore
      }
    )
    let interval = switch pollInterval {
    | Some(interval) if JsValue.isTruthy(interval) =>
      Some(Timer.setInterval(() => checkForNew()->ignore, interval))
    | _ => None
    }
    Some(
      () => {
        NativeApi.AppState.remove(subscription)
        interval->Option.forEach(Timer.clearInterval)
      },
    )
  }, (pollInterval, checkForNew))

let listTestID = testID =>
  switch testID {
  | Some(id) if id !== "" => Some(id ++ "-flatlist")
  | _ => None
  }

let fixedHeight = desktopFixedHeightOffset =>
  switch desktopFixedHeightOffset {
  | Some(offset) if JsValue.isTruthy(offset) => Offset(offset)
  | _ => Fixed(true)
  }

let contentStyle = () => Style.Object(
  dict{"minHeight": JsValue.toUnknown(NativeDimensions.get("window").height * 1.5)},
)
