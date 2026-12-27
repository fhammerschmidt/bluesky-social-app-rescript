// Generic bindings to @atproto/syntax; no dependency on the Bluesky app.
type t
type uriString

@module("@atproto/syntax") @new external make: string => t = "AtUri"
@module("@atproto/syntax") external isValid: string => bool = "isValidAtUri"
@get external collection: t => string = "collection"
@get external hostname: t => string = "hostname"
@get external host: t => string = "host"
@get external rkey: t => string = "rkey"
@send external toString: t => uriString = "toString"
@set external setHost: (t, string) => unit = "host"
@set external setCollection: (t, string) => unit = "collection"
@set external setRkey: (t, string) => unit = "rkey"
external uriStringToString: uriString => string = "%identity"

type validationOptions = {strict: bool}

@module("@atproto/syntax")
external isUriString: (string, validationOptions) => bool = "isAtUriString"

@module("@atproto/syntax") @scope("AtUri")
external makeRecord: (string, string, string) => t = "make"

@get external pathname: t => string = "pathname"

@get external collectionSafe: t => string = "collectionSafe"
@get external rkeySafe: t => string = "rkeySafe"

@get external href: t => string = "href"
