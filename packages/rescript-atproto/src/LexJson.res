// The ATProto codec retains CIDs, bytes and other lex values across JSON.
type value
@module("@atproto/lex") external lexToJsonArray: array<'a> => array<JSON.t> = "lexToJson"
@module("@atproto/lex") external jsonToLexArray: array<JSON.t> => array<value> = "jsonToLex"
@module("@atproto/lex") external utf8Len: string => int = "utf8Len"
