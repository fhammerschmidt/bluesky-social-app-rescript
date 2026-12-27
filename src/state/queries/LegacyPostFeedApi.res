module Types = LegacyPostFeedTypes

// Descriptors are stored as strings in TanStack's public keys. Parse only the
// internal source selection, keeping the existing prefix/fallback behavior.
type descriptor =
  | Following
  | DefaultFollowing
  | Author({actor: string, filter: option<string>})
  | Likes(string)
  | Custom(string)
  | List(string)
  | Posts(array<string>)
  | Demo

let parse = feedDesc =>
  switch feedDesc {
  | "following" => Following
  | "demo" => Demo
  | _ if feedDesc->String.startsWith("author") =>
    let parts = feedDesc->String.split("|")
    Author({actor: parts->Array.getUnsafe(1), filter: parts->Array.get(2)})
  | _ if feedDesc->String.startsWith("likes") =>
    Likes(feedDesc->String.split("|")->Array.getUnsafe(1))
  | _ if feedDesc->String.startsWith("feedgen") =>
    Custom(feedDesc->String.split("|")->Array.getUnsafe(1))
  | _ if feedDesc->String.startsWith("list") =>
    List(feedDesc->String.split("|")->Array.getUnsafe(1))
  | _ if feedDesc->String.startsWith("posts") =>
    Posts(
      feedDesc
      ->String.split("|")
      ->Array.getUnsafe(1)
      ->String.split(",")
      ->Array.filter(JsValue.isTruthy),
    )
  | _ => DefaultFollowing
  }

// Merge keeps the supplied parameters by reference. This narrows only the
// fields it reads, without rebuilding the app-owned cache-key object.
external mergeParams: Types.params => MergeFeedApi.mergeParams = "%identity"

let create = (feedDesc, feedParams: Types.params, feedTuners, userInterests, client, fallback) =>
  switch parse(feedDesc) {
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
