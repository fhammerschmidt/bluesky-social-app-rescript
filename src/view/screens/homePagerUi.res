// The Home route forwards raw navigation props, but only these values drive the pager.
@get external preferences: dict<unknown> => ProfileListScreenUi.preferences = "preferences"

@get
external pinnedFeedInfos: dict<unknown> => array<FeedQueries.savedFeedSourceInfo> =
  "pinnedFeedInfos"

type feedViewPrefs
@get external feedViewPrefs: ProfileListScreenUi.preferences => feedViewPrefs = "feedViewPrefs"
@get external mergeEnabled: feedViewPrefs => Nullable.t<bool> = "lab_mergeFeedEnabled"
type feedParams = {mergeFeedEnabled: bool, mergeFeedSources: array<string>}

@module("#/lib/hooks/useSetTitle") external useSetTitle: Nullable.t<string> => unit = "useSetTitle"
@module("#/lib/hooks/useOTAUpdates") external useOTAUpdates: unit => unit = "useOTAUpdates"

@module("#/lib/notifications/notifications")
external useRequestNotificationsPermission: unit => [#Home] => promise<unit> =
  "useRequestNotificationsPermission"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

@module("#/state/events") external emitSoftReset: unit => unit = "emitSoftReset"

@module("#/storage/hooks/demo-mode")
external useDemoMode: unit => (bool, bool => unit) = "useDemoMode"

@module("#/view/com/util/MainScrollProvider")
external useHomeHeaderMode: unit => Bindings.Reanimated.sharedValue<float> = "useHomeHeaderMode"

@module("#/lib/constants") external prodDefaultFeed: string => string = "PROD_DEFAULT_FEED"
@module("#/lib/constants") external discoverFeedUri: string = "DISCOVER_FEED_URI"

type displayMetric = {index: int, feedType: string, feedUrl: string, reason?: [#focus]}

@send
external displayMetric: (PostUi.analytics, @as("home:feedDisplayed") _, displayMetric) => unit =
  "metric"

type pagerMethods
@send external setPage: (pagerMethods, int) => unit = "setPage"
type scrollState = [#idle | #dragging | #settling]
type tabBarProps = dict<unknown>

module Pager = {
  type props = {
    key?: string,
    ref?: React.ref<Nullable.t<pagerMethods>>,
    testID: string,
    initialPage?: int,
    onPageSelected: int => unit,
    onTabPressed?: option<int> => unit,
    onPageScrollStateChanged?: scrollState => unit,
    renderTabBar: tabBarProps => React.element,
    children: React.element,
  }

  @module("#/view/com/pager/Pager") external make: React.component<props> = "Pager"
}

module DemoPager = {
  type props = {
    ref: React.ref<Nullable.t<pagerMethods>>,
    testID: string,
    onPageSelected: int => unit,
    renderTabBar: tabBarProps => React.element,
    initialPage: int,
    children: React.element,
  }

  @module("#/view/com/pager/Pager") external make: React.component<props> = "Pager"
}

@module("#/view/com/home/HomeHeader")
external header: React.component<dict<unknown>> = "HomeHeader"

type pageProps = {
  key?: string,
  testID: string,
  isPageFocused: bool,
  isPageAdjacent: bool,
  feed: string,
  renderEmptyState: unit => React.element,
  feedInfo: Nullable.t<FeedQueries.savedFeedSourceInfo>,
}

// The three existing call shapes deliberately differ in which props are present.
module FeedPage = {
  @module("#/view/com/feeds/FeedPage") external make: React.component<pageProps> = "FeedPage"
}

module FollowingPage = {
  type props = {
    key?: string,
    testID: string,
    isPageFocused: bool,
    isPageAdjacent: bool,
    feed: string,
    feedParams: feedParams,
    renderEmptyState: unit => React.element,
    renderEndOfFeed: unit => React.element,
    feedInfo: Nullable.t<FeedQueries.savedFeedSourceInfo>,
  }

  @module("#/view/com/feeds/FeedPage") external make: React.component<props> = "FeedPage"
}

module CustomPage = {
  type props = {
    key?: string,
    testID: string,
    isPageFocused: bool,
    isPageAdjacent: bool,
    feed: string,
    renderEmptyState: unit => React.element,
    savedFeedConfig: RescriptAtproto.SavedFeed.t,
    feedInfo: Nullable.t<FeedQueries.savedFeedSourceInfo>,
  }

  @module("#/view/com/feeds/FeedPage") external make: React.component<props> = "FeedPage"
}

module FollowingEmpty = {
  type props = {}

  @module("#/view/com/posts/FollowingEmptyState")
  external make: React.component<props> = "FollowingEmptyState"
}

module CustomEmpty = {
  type props = {}

  @module("#/view/com/posts/CustomFeedEmptyState")
  external make: React.component<props> = "CustomFeedEmptyState"
}

type endOfFeed = unit => React.element

@module("#/view/com/posts/FollowingEndOfFeed")
external followingEnd: endOfFeed = "FollowingEndOfFeed"
