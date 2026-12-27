module Types = LegacyPostFeedTypes

// Merge keeps the supplied parameters by reference. This narrows only the
// fields it reads, without rebuilding the app-owned cache-key object.
external mergeParams: Types.params => MergeFeedApi.mergeParams = "%identity"

let create = (feedDesc, feedParams: Types.params, feedTuners, userInterests, client, fallback) =>
  switch PostFeedDescriptor.parse(feedDesc) {
  | Following if feedParams.mergeFeedEnabled === Some(true) =>
    MergeFeedApi.make({
      client,
      feedParams: mergeParams(feedParams),
      feedTuners,
      ?userInterests,
    })->Types.mergeApi
  | Following if fallback => HomeFeedApi.make({client, ?userInterests})->Types.simpleApi
  | Following | DefaultFollowing => FollowingFeedApi.make({client: client})->Types.simpleApi
  | Author({actor, filter}) =>
    AuthorFeedApi.make({client, feedParams: {actor, ?filter}})->Types.simpleApi
  | Likes(actor) => LikesFeedApi.make({client, feedParams: {actor: actor}})->Types.simpleApi
  | Custom(feed) =>
    CustomFeedApi.make({client, feedParams: {feed: feed}, ?userInterests})->Types.simpleApi
  | List(list) => ListFeedApi.make({client, feedParams: {list: list}})->Types.simpleApi
  | Posts(uris) => PostListFeedApi.make({client, feedParams: {uris: uris}})->Types.postListApi
  | Demo => DemoFeedApi.make({client: client})->Types.simpleApi
  }
