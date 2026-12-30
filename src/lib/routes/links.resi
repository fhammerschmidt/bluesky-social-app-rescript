type profileInfo = {did: string, handle: string}
// JS callers may additionally supply variadic path segments.
@inline(never) let makeProfileLink: profileInfo => string
@inline(never) let makeListLink: (string, string) => string
type feedCacheKey = [#discover | #explore]
let makeCustomFeedLink: (string, string, option<string>, option<feedCacheKey>) => string
let makeTagLink: string => string
let makeTopicLink: string => string
type searchProps = {query: string, from?: string}
let makeSearchLink: searchProps => string
type starterPack = {uri: string, creator: {handle: string}}
@unboxed type starterPackOrName = Name(string) | View(starterPack)
let makeStarterPackLink: (starterPackOrName, option<string>) => string
