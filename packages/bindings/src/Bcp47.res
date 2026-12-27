// bcp-47 returns null when no language can be extracted from a tag.
type result = {language: Null.t<string>}
@module("bcp-47") external parse: string => result = "parse"
