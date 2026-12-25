// FeedPage's incoming open props are spread unchanged into the mounted inner
// component. Read its known fields without dropping explicit undefined.
type rawProps = dict<unknown>
@get external testID: rawProps => Nullable.t<string> = "testID"
@get external isPageFocused: rawProps => bool = "isPageFocused"
@get external isPageAdjacent: rawProps => bool = "isPageAdjacent"
@get external feed: rawProps => string = "feed"
@get external feedParams: rawProps => Nullable.t<CustomFeedUi.feedParams> = "feedParams"
@get external renderEmptyState: rawProps => unit => React.element = "renderEmptyState"
@get external renderEndOfFeed: rawProps => Nullable.t<unit => React.element> = "renderEndOfFeed"

@get
external savedFeedConfig: rawProps => Nullable.t<RescriptAtproto.SavedFeed.t> = "savedFeedConfig"

@get external feedInfo: rawProps => FeedSourceInfo.t = "feedInfo"

@module("#/state/home-badge") external useSetHomeBadge: unit => bool => unit = "useSetHomeBadge"

@module("#/lib/routes/helpers")
external getRootNavigation: Bindings.ReactNavigation.navigation => Bindings.ReactNavigation.navigation =
  "getRootNavigation"

type tabState

@module("#/lib/routes/helpers")
external getTabState: (Bindings.ReactNavigation.state, string) => tabState = "getTabState"

@module("#/lib/routes/helpers") @scope("TabState") external insideAtRoot: tabState = "InsideAtRoot"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/lib/constants") external discoverFeedUri: string = "DISCOVER_FEED_URI"

type refreshReason = [#"soft-reset" | #"load-latest"]
type refreshMetric = {feedType: string, feedUrl: string, reason: refreshReason}

@send
external refreshMetric: (PostUi.analytics, @as("feed:refresh") _, refreshMetric) => unit = "metric"

type scrollOptions = {animated: bool, offset: float}

let scrollToTop = (scrollElRef: ProfileSectionUi.listRef, headerOffset: float) =>
  switch scrollElRef.current {
  | Nullable.Value(list) =>
    let options: scrollOptions = {animated: isNative, offset: -headerOffset}
    list->AddMembersFlowUi.scrollToOffset(options :> AddMembersFlowUi.scrollToOffset)
  | _ => ()
  }

let isAtHomeRoot = navigation =>
  getTabState(navigation->getRootNavigation->Bindings.ReactNavigation.getState, "Home") ===
    insideAtRoot

let feedType = feed => feed->String.split("|")->Array.getUnsafe(0)

let postTestID = testID =>
  switch testID {
  | Nullable.Value(value) if Bindings.JsValue.isTruthy(value) => Nullable.make(value ++ "-feed")
  | _ => Nullable.undefined
  }

module MainScrollProvider = {
  type props = {children: React.element}

  @module("#/view/com/util/MainScrollProvider")
  external make: React.component<props> = "MainScrollProvider"
}

module PostFeed = {
  type props = {
    testID: Nullable.t<string>,
    enabled: bool,
    feed: string,
    feedParams: Nullable.t<CustomFeedUi.feedParams>,
    pollInterval: float,
    disablePoll: bool,
    scrollElRef: ProfileSectionUi.listRef,
    onScrolledDownChange: bool => unit,
    onHasNew: bool => unit,
    renderEmptyState: unit => React.element,
    renderEndOfFeed: Nullable.t<unit => React.element>,
    headerOffset: float,
    savedFeedConfig: Nullable.t<RescriptAtproto.SavedFeed.t>,
    isVideoFeed: bool,
  }

  @module("#/view/com/posts/PostFeed") external make: React.component<props> = "PostFeed"
}

// The original composer press callback discards any JavaScript return value.
@get
external openComposerValue: ProfileListScreenUi.composer => ProfileListScreenUi.composerParams => unknown =
  "openComposer"
