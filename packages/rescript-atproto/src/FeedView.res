// The SDK's app.bsky.feed.defs.GeneratorView is an open lexicon record.
type t
@get external uri: t => string = "uri"
@get external displayName: t => string = "displayName"
@get external avatar: t => Nullable.t<string> = "avatar"
