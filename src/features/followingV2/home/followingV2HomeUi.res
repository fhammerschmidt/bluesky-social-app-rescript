// The Following-v2 fork intentionally uses its own FeedPage implementation
// and does not pass the legacy Home merge-feed parameters.
module FeedPage = {
  @module("#/features/followingV2/home/FollowingV2FeedPage")
  external make: React.component<HomePagerUi.pageProps> = "FeedPage"
}

module CustomPage = {
  @module("#/features/followingV2/home/FollowingV2FeedPage")
  external make: React.component<HomePagerUi.CustomPage.props> = "FeedPage"
}

module FollowingPage = {
  type props = {
    key?: string,
    testID: string,
    isPageFocused: bool,
    isPageAdjacent: bool,
    feed: string,
    renderEmptyState: unit => React.element,
    renderEndOfFeed: unit => React.element,
    feedInfo: Nullable.t<FeedQueries.savedFeedSourceInfo>,
  }

  @module("#/features/followingV2/home/FollowingV2FeedPage")
  external make: React.component<props> = "FeedPage"
}
