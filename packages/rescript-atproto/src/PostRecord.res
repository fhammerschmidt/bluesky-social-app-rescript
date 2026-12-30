// Open app.bsky.feed.post record. The facet representation is supplied by the caller.
type t<'facet>
@get external text: t<'facet> => string = "text"
@get external facets: t<'facet> => Nullable.t<array<'facet>> = "facets"
@get external tags: t<'facet> => Nullable.t<array<string>> = "tags"
@get external langs: t<'facet> => Nullable.t<array<string>> = "langs"

// Lexicon reply references are open SDK records; only URI is needed for traversal.
type replyRef = {uri: string}
type reply = {parent: replyRef, root: replyRef}
@get @return(nullable) external reply: t<'facet> => option<reply> = "reply"

// A post-view record is an open SDK value, not necessarily a validated PostRecord.
@get external rawReply: unknown => unknown = "reply"
