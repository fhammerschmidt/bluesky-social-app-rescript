type cacheKey = [#discover | #explore]

type feedParams = {
  mergeFeedEnabled?: bool,
  mergeFeedSources?: array<string>,
  feedCacheKey: option<cacheKey>,
}

type routeParams = {name: string, rkey: string, feedCacheKey?: cacheKey}
type route = {params: routeParams}
type screenProps = {route: route}
type emptyProps = {}

@module("#/lib/constants") external trendingDid: string = "TRENDING_DID"
@module("#/lib/constants") external trendingHandle: string = "TRENDING_HANDLE"
@module("#/lib/constants") external videoFeedUris: array<string> = "VIDEO_FEED_URIS"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs", "contentModeVideo"))
external contentModeVideo: string = "value"

@get external contentMode: FeedSourceInfo.t => Nullable.t<string> = "contentMode"

type feedback

@module("#/features/feedFeedback")
external useFeedFeedback: (FeedSourceInfo.t, bool, [#feed]) => feedback = "useFeedFeedback"

module FeedbackProvider = {
  type props = {value: feedback, children: React.element}
  @module("#/features/feedFeedback") external make: React.component<props> = "FeedFeedbackProvider"
}

module Header = {
  type props = {info: FeedSourceInfo.t, isTrending: bool}

  @module("#/screens/CustomFeed/components/CustomFeedHeader")
  external make: React.component<props> = "CustomFeedHeader"
}

module HeaderSkeleton = {
  @module("#/screens/CustomFeed/components/CustomFeedHeader")
  external make: React.component<emptyProps> = "CustomFeedHeaderSkeleton"
}

module PostFeedSkeleton = {
  @module("#/components/PostFeedSkeleton")
  external make: React.component<emptyProps> = "PostFeedSkeleton"
}

module Content = {
  type props = {children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Content"
}

module ErrorScreen = {
  type props = {showHeader: bool, title: string, message: string, onPressTryAgain: unit => unit}
  @module("#/view/com/util/error/ErrorScreen") external make: React.component<props> = "ErrorScreen"
}

module PostFeed = {
  type props = {
    enabled: bool,
    description: Nullable.t<Bindings.RichText.t>,
    feed: string,
    feedParams: option<feedParams>,
    pollInterval: float,
    disablePoll: bool,
    onHasNew: bool => unit,
    scrollElRef: ProfileSectionUi.listRef,
    onScrolledDownChange: bool => unit,
    renderEmptyState: unit => React.element,
    isVideoFeed: bool,
  }

  @module("#/view/com/posts/PostFeed") external make: React.component<props> = "PostFeed"
}

module PostLikedBy = {
  type props = {uri: string}

  @module("#/view/com/post-thread/PostLikedBy")
  external make: React.component<props> = "PostLikedBy"
}
