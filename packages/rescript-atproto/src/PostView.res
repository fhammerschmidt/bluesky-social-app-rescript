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
@get external like: viewer => Nullable.t<string> = "like"
@get external repost: viewer => Nullable.t<string> = "repost"
@get external replyDisabled: viewer => Nullable.t<bool> = "replyDisabled"
@get external replyCount: t => Nullable.t<float> = "replyCount"
@get external likeCount: t => Nullable.t<float> = "likeCount"
@get external repostCount: t => Nullable.t<float> = "repostCount"
@get external quoteCount: t => Nullable.t<float> = "quoteCount"
@get external viewCount: t => option<float> = "viewCount"
@get external bookmarkCount: t => Nullable.t<float> = "bookmarkCount"
@get external repostCountPresent: t => float = "repostCount"
@get external quoteCountPresent: t => float = "quoteCount"
@get external bookmarkCountPresent: t => float = "bookmarkCount"

@get external authorHandle: author => string = "handle"

@set external setReplyCount: (t, float) => unit = "replyCount"

@set external setViewer: (t, viewer) => unit = "viewer"

// Both unavailable feed view kinds carry the original URI.
type unavailable
@get external unavailableUri: unavailable => string = "uri"

@get external threadMuted: viewer => Nullable.t<bool> = "threadMuted"
