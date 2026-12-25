// Generic ATProto blob references, including the legacy representation.
type t
@module("@atproto/lex") external cidString: t => string = "getBlobCidString"

@module("@atproto/lex")
external cidStringOptional: Nullable.t<t> => option<string> = "getBlobCidString"
