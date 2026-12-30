let flatten = style =>
  NativeApi.StyleSheet.flatten(style)->Nullable.fromOption->Nullable.toOption->Option.getOr(dict{})

let flattenToCSS = style => NativeApi.StyleSheet.flattenCss(style)->Option.getOr({})

type padding = {paddingTop: float, paddingBottom: float, paddingLeft: float, paddingRight: float}
@get_index @return(nullable) external read: (dict<unknown>, string) => option<unknown> = ""
let number = value => typeof(value) == #number ? JsValue.toNumberValue(value) : 0.0

let edge = (style, edge, axis) =>
  switch read(style, edge) {
  | Some(value) => number(value)
  | None =>
    switch read(style, axis) {
    | Some(value) => number(value)
    | None => read(style, "padding")->Option.map(number)->Option.getOr(0.0)
    }
  }

let extractPadding = style => {
  let style = flatten(style)
  {
    paddingTop: edge(style, "paddingTop", "paddingVertical"),
    paddingBottom: edge(style, "paddingBottom", "paddingVertical"),
    paddingLeft: edge(style, "paddingLeft", "paddingHorizontal"),
    paddingRight: edge(style, "paddingRight", "paddingHorizontal"),
  }
}
