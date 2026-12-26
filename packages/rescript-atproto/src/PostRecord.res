// Open app.bsky.feed.post record. The facet representation is supplied by the caller.
type t<'facet>
@get external text: t<'facet> => string = "text"
@get external facets: t<'facet> => Nullable.t<array<'facet>> = "facets"
@get external tags: t<'facet> => Nullable.t<array<string>> = "tags"
@get external langs: t<'facet> => Nullable.t<array<string>> = "langs"
