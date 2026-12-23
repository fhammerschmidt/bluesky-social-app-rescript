type extension
type schema
type json = dict<unknown>
type parser
type node
type fragment
type slice
type parseOptions = {preserveWhitespace: [#full]}
@module("@tiptap/core") external getSchema: array<extension> => schema = "getSchema"
@module("@tiptap/pm/model") @scope("DOMParser") external fromSchema: schema => parser = "fromSchema"
@send external parse: (parser, Dom.element, parseOptions) => node = "parse"
@send external toJSON: node => json = "toJSON"
