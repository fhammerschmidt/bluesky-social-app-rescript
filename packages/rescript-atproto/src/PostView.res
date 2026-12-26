// Open app.bsky.feed.defs.PostView record.
type t
@get external uri: t => string = "uri"
@get external embed: t => unknown = "embed"
@get external record: t => unknown = "record"

@get external cid: t => string = "cid"
type viewer = {embeddingDisabled: Nullable.t<bool>}
@get external viewer: t => Nullable.t<viewer> = "viewer"

type author = {did: string}
@get external author: t => author = "author"
let authorDid = post => author(post).did

@get external uriString: t => Identifiers.uriString = "uri"
@get external indexedAt: t => string = "indexedAt"
@get external editedAt: t => Nullable.t<string> = "editedAt"

@set external setType: (t, [#"app.bsky.feed.defs#postView"]) => unit = "$type"

@get external bookmarked: viewer => Nullable.t<bool> = "bookmarked"
