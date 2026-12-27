// Opaque ATProto-branded strings; reading them as a plain string is safe.
type cidString
type uriString
external cidToString: cidString => string = "%identity"
external uriToString: uriString => string = "%identity"

@module("@atproto/syntax") external isValidDid: string => bool = "isValidDid"

// The SDK predicate explicitly handles arbitrary unknown input.
@module("@atproto/syntax")
external isValidDidUnknown: unknown => bool = "isValidDid"

@module("@atproto/syntax") external currentDatetimeString: unit => string = "currentDatetimeString"

@module("@atproto/lex") external isDidString: string => bool = "isDidString"
