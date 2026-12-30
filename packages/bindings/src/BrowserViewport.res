@instanceOf("HTMLMetaElement") type meta
@unboxed type metaValue = Meta(meta) | OtherMeta(dict<unknown>) | @as(null) NoMeta

@val @scope("document")
external queryViewport: @as("meta[name=\"viewport\"]") _ => metaValue = "querySelector"

@get external content: meta => string = "content"
@set external setContent: (meta, string) => unit = "content"

@instanceOf("HTMLInputElement") type input
@instanceOf("HTMLTextAreaElement") type textarea
@instanceOf("HTMLElement") type element

@unboxed
type focusTarget =
  | Input(input)
  | Textarea(textarea)
  | Element(element)
  | Other(dict<unknown>)
  | @as(null) NoTarget

@get external inputType: input => string = "type"
@get external inputEditable: input => bool = "isContentEditable"
@get external isEditable: element => bool = "isContentEditable"

type focusEvent = {target: focusTarget}
type focusKind = [#focus | #blur]

@val @scope("document")
external addFocusCapture: (focusKind, focusEvent => unit, @as(json`true`) _) => unit =
  "addEventListener"

@val @scope("document")
external removeFocusCapture: (focusKind, focusEvent => unit, @as(json`true`) _) => unit =
  "removeEventListener"
