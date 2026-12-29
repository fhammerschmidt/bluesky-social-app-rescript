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

type parsedParts = {
  authority: string,
  collection?: string,
  rkey?: string,
  query?: string,
  hash?: string,
}

@tag("success")
type parseResult =
  | @as(true) Parsed({value: parsedParts})
  | @as(false) Invalid({message: string})

type parsed = {uri: Identifiers.uriString, parts: parsedParts}

@module("@atproto/syntax")
external parseAtUriString: string => parseResult = "parseAtUriString"

// The native parser establishes the AT URI brand without normalizing its text.
external validatedUriString: string => Identifiers.uriString = "%identity"

let parse = input =>
  switch parseAtUriString(input) {
  | Parsed({value: parts}) => Some({uri: validatedUriString(input), parts})
  | Invalid(_) => None
  }
