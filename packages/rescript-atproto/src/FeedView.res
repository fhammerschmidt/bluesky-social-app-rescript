// The SDK's app.bsky.feed.defs.GeneratorView is an open lexicon record.
type t
@get external uri: t => string = "uri"
@get external displayName: t => string = "displayName"
@get external avatar: t => Nullable.t<string> = "avatar"
@get external description: t => Nullable.t<string> = "description"
@get external likeCount: t => Nullable.t<float> = "likeCount"
type creator
@get external creator: t => creator = "creator"
@get external creatorHandle: creator => string = "handle"
@get external creatorDid: creator => string = "did"

@get external cid: t => string = "cid"
@get external acceptsInteractions: t => Nullable.t<bool> = "acceptsInteractions"
@get external contentMode: t => Nullable.t<string> = "contentMode"
type viewer = {like: Nullable.t<string>}
@get external viewer: t => Nullable.t<viewer> = "viewer"

@get external did: t => string = "did"
