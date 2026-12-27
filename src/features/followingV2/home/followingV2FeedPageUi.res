type feedParams = {feedCacheKey?: [#discover | #explore]}
@get external feedParams: FeedPageUi.rawProps => Nullable.t<feedParams> = "feedParams"
type postFeedRef
@send external refresh: postFeedRef => promise<unit> = "refresh"

module PostFeed = {
  type props = {
    testID: Nullable.t<string>,
    enabled: bool,
    isActive: bool,
    feed: string,
    feedParams: Nullable.t<feedParams>,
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
    ref: React.ref<Nullable.t<postFeedRef>>,
  }

  @module("#/features/followingV2/home/FollowingV2PostFeed")
  external make: React.component<props> = "PostFeed"
}
