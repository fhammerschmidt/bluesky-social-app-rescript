// SVG lengths and paint values retain their actual native representations.
// Extra native props are forwarded through the original open SVG boundary.
type props = {
  width?: NativeSvg.length,
  height?: NativeSvg.length,
  fill?: unknown,
  style?: NativeStyle.t,
  viewBox?: string,
  testID?: string,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessible?: bool,
  ref?: ReactRef.t<NativeSvg.instance>,
}

let size = (width, radix) => {
  let width = switch width {
  | Some(value) if JsValue.isTruthy(value) => JsValue.toString(value)
  | _ => "32"
  }
  switch radix {
  | Some(radix) => Float.parseInt(width, ~radix)
  | None => Float.parseInt(width)
  }
}

let paint = (fill, fallback) =>
  switch fill {
  | Some(value) if JsValue.isTruthy(value) => value
  | _ => fallback
  }

let svgProps = (props: props, viewBox, size: float, ratio: float, children) => {
  let rest = JsObject.omitBabelRest(props, ["fill"])
  dict{
    "fill": JsValue.toUnknown("none"),
    "viewBox": JsValue.toUnknown(viewBox),
    ...rest,
    "width": JsValue.toUnknown(size),
    "height": JsValue.toUnknown(size * ratio),
    "children": JsValue.toUnknown(children),
  }
}
