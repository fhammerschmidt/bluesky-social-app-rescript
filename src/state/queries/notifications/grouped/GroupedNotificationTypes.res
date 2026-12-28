// The feeds supported by getGroupedNotifications.
type feed = [#all | #"people-i-follow" | #conversations | #followers | #activity]

type page<'notification> = {
  cursor?: string,
  seenAt?: string,
  notifications: array<'notification>,
  newestAt: option<float>,
}

let isNonEmpty = items => JsArray.rawLength(items) > 0.0

// A non-empty array keeps the original response's identity. Construct it only
// after checking its length or by supplying a first element.
type nonEmptyArray<'a>
external asArray: nonEmptyArray<'a> => array<'a> = "%identity"
external checkedArray: array<'a> => nonEmptyArray<'a> = "%identity"
let toNonEmpty = items => isNonEmpty(items) ? Some(checkedArray(items)) : None
let singleton = first => checkedArray([first])

type profile = ProfileModeration.view
type post = RescriptAtproto.PostView.t
type generator = RescriptAtproto.FeedView.t
type starterPack = RescriptAtproto.StarterPackView.t<profile>

@tag("type")
type parentPost =
  | @as("post") Post({post: post})
  | @as("blocked") Blocked({})
  | @as("notFound") NotFound({})

type base = {id: string, isRead: bool, indexedAt: string, count: float}
type actorGroup = {actors: nonEmptyArray<profile>, actorDids: array<string>}
type postGroup = {postUris: array<string>}
type subscribedItem = {actor: profile, post: post, parent?: parentPost}

// The tag and fields are the SDK/API-facing JS shape, not a second representation.
@tag("type")
type notificationView =
  | @as("like") Like({...base, ...actorGroup, post: post})
  | @as("multiPostLike")
  MultiPostLike({...base, ...postGroup, actor: profile, posts: nonEmptyArray<post>})
  | @as("multiPostRepost")
  MultiPostRepost({...base, ...postGroup, actor: profile, posts: nonEmptyArray<post>})
  | @as("multiPostLikeViaRepost")
  MultiPostLikeViaRepost({...base, ...postGroup, actor: profile, posts: nonEmptyArray<post>})
  | @as("multiPostRepostViaRepost")
  MultiPostRepostViaRepost({...base, ...postGroup, actor: profile, posts: nonEmptyArray<post>})
  | @as("repost") Repost({...base, ...actorGroup, post: post})
  | @as("likeViaRepost") LikeViaRepost({...base, ...actorGroup, post: post, viaRepost: string})
  | @as("repostViaRepost") RepostViaRepost({...base, ...actorGroup, post: post, viaRepost: string})
  | @as("follow") Follow({...base, ...actorGroup, starterPack?: starterPack})
  | @as("subscribedPost")
  SubscribedPost({...base, ...postGroup, items: nonEmptyArray<subscribedItem>})
  | @as("generatorLike") GeneratorLike({...base, ...actorGroup, generator: generator})
  | @as("reply") Reply({...base, post: post, parent: parentPost})
  | @as("quote") Quote({...base, post: post, parent?: parentPost})
  | @as("mention") Mention({...base, post: post, parent?: parentPost})
  | @as("followBack") FollowBack({...base, actor: profile, starterPack?: starterPack})
  | @as("verified") Verified({...base, actor: profile})
  | @as("unverified") Unverified({...base, actor: profile})
  | @as("starterPackJoined") StarterPackJoined({...base, actor: profile, starterPack: starterPack})
  | @as("contactMatch") ContactMatch({...base, actor: profile})

// Only these notification kinds can be from several people. Keep the narrower
// input shape for the group-specific people UI instead of accepting any kind.
@tag("type")
type groupNotification =
  | @as("like") GroupLike({...base, ...actorGroup, post: post})
  | @as("repost") GroupRepost({...base, ...actorGroup, post: post})
  | @as("likeViaRepost") GroupLikeViaRepost({...base, ...actorGroup, post: post, viaRepost: string})
  | @as("repostViaRepost")
  GroupRepostViaRepost({...base, ...actorGroup, post: post, viaRepost: string})
  | @as("generatorLike") GroupGeneratorLike({...base, ...actorGroup, generator: generator})
  | @as("follow") GroupFollow({...base, ...actorGroup, starterPack?: starterPack})
  | @as("subscribedPost")
  GroupSubscribedPost({...base, ...postGroup, items: nonEmptyArray<subscribedItem>})

type viewType = [
  | #like
  | #multiPostLike
  | #multiPostRepost
  | #multiPostLikeViaRepost
  | #multiPostRepostViaRepost
  | #repost
  | #likeViaRepost
  | #repostViaRepost
  | #follow
  | #subscribedPost
  | #generatorLike
  | #reply
  | #quote
  | #mention
  | #followBack
  | #verified
  | #unverified
  | #starterPackJoined
  | #contactMatch
]

@get external kind: notificationView => viewType = "type"
type hydratedPage = page<notificationView>
