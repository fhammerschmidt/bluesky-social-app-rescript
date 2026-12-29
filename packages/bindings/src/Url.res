// Native host URL objects, not wrappers.
@instanceOf("URL")
type t

type searchParams

@new external make: string => t = "URL"
@new external makeWithBase: (string, string) => t = "URL"
@new external params: string => searchParams = "URLSearchParams"
@get external pathname: t => string = "pathname"
@get external searchParams: t => searchParams = "searchParams"
@send external toString: t => string = "toString"
@send external get: (searchParams, string) => Null.t<string> = "get"
@send external set: (searchParams, string, string) => unit = "set"
@send external has: (searchParams, string) => bool = "has"
@send external delete: (searchParams, string) => unit = "delete"
@send external paramsToString: searchParams => string = "toString"

@unboxed
type input = String(string) | Url(t)

@new external makeInput: input => t = "URL"
@new external makeInputWithBase: (input, option<input>) => t = "URL"
@get external host: t => string = "host"
@get external hostname: t => string = "hostname"
@get external protocol: t => string = "protocol"
@get external search: t => string = "search"
@get external hash: t => string = "hash"
@set external setHash: (t, string) => unit = "hash"
@set external setPathname: (t, string) => unit = "pathname"
@get external href: t => string = "href"
@set external setHostname: (t, string) => unit = "hostname"

@new external emptyParams: unit => searchParams = "URLSearchParams"

@val external encodeURIComponent: string => string = "encodeURIComponent"
@send external entries: searchParams => Iterable.t<(string, string)> = "entries"
