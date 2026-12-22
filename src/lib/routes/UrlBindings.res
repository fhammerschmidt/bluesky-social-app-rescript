// The narrow host URL API used by this routing subsystem. These are native
// JavaScript objects, not wrappers; callers can keep using URL instances.
type url
type searchParams
type atUri
type atUriString

@new external make: string => url = "URL"
@new external makeWithBase: (string, string) => url = "URL"
@new external params: string => searchParams = "URLSearchParams"
@get external pathname: url => string = "pathname"
@get external searchParams: url => searchParams = "searchParams"
@send external urlToString: url => string = "toString"
@send external get: (searchParams, string) => Null.t<string> = "get"
@send external set: (searchParams, string, string) => unit = "set"
@send external has: (searchParams, string) => bool = "has"
@send external delete: (searchParams, string) => unit = "delete"
@send external paramsToString: searchParams => string = "toString"

@module("@atproto/syntax") @new external atUri: string => atUri = "AtUri"
@module("@atproto/syntax") external isValidAtUri: string => bool = "isValidAtUri"
@get external collection: atUri => string = "collection"
@get external hostname: atUri => string = "hostname"
@get external rkey: atUri => string = "rkey"
@send external atUriToString: atUri => atUriString = "toString"
