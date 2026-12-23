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

@module("@tiptap/extension-document") external document: extension = "Document"
@module("@tiptap/extension-hard-break") external hardbreak: extension = "default"
@module("@tiptap/extension-history") external history: extension = "default"
@module("@tiptap/extension-mention") external mention: extension = "Mention"
@module("@tiptap/extension-paragraph") external paragraph: extension = "Paragraph"
@module("@tiptap/extension-placeholder") external placeholder: extension = "Placeholder"
@module("@tiptap/extension-text") external text: extension = "Text"
@send external configure: (extension, 'options) => extension = "configure"
@get external extensionName: extension => string = "name"
type placeholderOptions = {mutable placeholder: option<string>}
@get external placeholderOptions: extension => placeholderOptions = "options"
type nodeType = {schema: schema}
@get external nodeType: node => nodeType = "type"
type resolvedPos = {doc: node, pos: int}
@module("@tiptap/pm/model") @scope("Node") external fromJSON: (schema, json) => node = "fromJSON"

@module("@tiptap/pm/model") @scope("Fragment")
external fromArray: array<node> => fragment = "fromArray"

@module("@tiptap/pm/model") @scope("Slice") external maxOpen: fragment => slice = "maxOpen"
@send external textBetween: (node, int, int, string) => string = "textBetween"

@get external isText: node => bool = "isText"
@get @return(nullable) external nodeText: node => option<string> = "text"
@get external textContent: node => string = "textContent"
@send external descendants: (node, (node, int) => unit) => unit = "descendants"
