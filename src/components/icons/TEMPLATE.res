module Svg = NativeSvg
module Style = NativeStyle

type iconProps = Svg.props
type icon = React.component<iconProps>

// Generated icons accept open SVG props. A sized icon selects a typed subset
// of that existing JS object contract without changing the component identity.
type size = [#"2xs" | #xs | #sm | #md | #lg | #xl | #"2xl" | #"3xl" | #"4xl"]
type sizedProps = {size: size, fill: string}
external sized: icon => React.component<sizedProps> = "%identity"
@get external glyph: icon => option<string> = "glyph"
type commonProps = dict<unknown>

@get external fill: commonProps => string = "fill"
@get external width: commonProps => float = "width"
@get external height: commonProps => float = "height"
@get external viewBox: commonProps => string = "viewBox"
@get external style: commonProps => Style.t = "style"
@get external gradient: commonProps => React.element = "gradient"
@get external svgPaths: icon => array<string> = "svgPaths"
@set external setSvgPaths: (icon, array<string>) => unit = "svgPaths"
@set external setSvgViewBox: (icon, string) => unit = "svgViewBox"
@set external setSvgStrokeWidth: (icon, float) => unit = "svgStrokeWidth"

type dimensions = {width: float, height: float}

let useIconDimensions = props => {
  let common = Common.useCommonSVGProps(props, None)
  {width: width(common), height: height(common)}
}

@get external iconStyle: iconProps => Style.t = "style"
let withIconStyle = (props, style) => ObjectSpread.copyUpdate(props, () => {"style": style})

type singlePath = {
  path: string,
  viewBox?: string,
  strokeWidth?: float,
  strokeLinecap?: string,
  strokeLinejoin?: string,
  glyph?: string,
}

type multiPath = {paths: array<string>, viewBox?: string}

@tag("type")
type generatedElement =
  | @as("path")
  Path({
      d: string,
      fill?: string,
      stroke?: string,
      strokeWidth?: float,
      strokeLinecap?: string,
      strokeLinejoin?: string,
      fillRule?: string,
      clipRule?: string,
    })
  | @as("circle")
  Circle({
      cx: float,
      cy: float,
      r: float,
      fill?: string,
      stroke?: string,
      strokeWidth?: float,
      strokeLinecap?: string,
      strokeLinejoin?: string,
    })
  | @as("rect")
  Rect({
      x: float,
      y: float,
      width: float,
      height: float,
      rx?: float,
      ry?: float,
      fill?: string,
      stroke?: string,
      strokeWidth?: float,
      strokeLinecap?: string,
      strokeLinejoin?: string,
    })

type generated = {elements: array<generatedElement>, viewBox: string, glyph?: string}

// Preserve the actual open rest object, including nonstandard native props.
// useCommonSVGProps returns a freshly created ordinary record after reading
// the incoming props; the fields removed here are not passed to SVG.
let rootProps = (common, ref, children, ~hasGradient) => {
  let rest = dict{...common}
  ["fill", "width", "height", "viewBox", "style"]->Array.forEach(key => rest->Dict.delete(key))
  if hasGradient {
    rest->Dict.delete("gradient")
  }
  dict{
    "fill": JsValue.toUnknown("none"),
    ...rest,
    "ref": JsValue.toUnknown(ref),
    "viewBox": JsValue.toUnknown(common->viewBox),
    "width": JsValue.toUnknown(common->width),
    "height": JsValue.toUnknown(common->height),
    "style": JsValue.toUnknown(Style.Array([common->style])),
    "children": JsValue.toUnknown(children),
  }
}

let finish = (icon, paths, viewBox, strokeWidth) => {
  icon->setSvgPaths(paths)
  icon->setSvgViewBox(viewBox)
  icon->setSvgStrokeWidth(strokeWidth)
}

// This manually defined sample is kept as part of the original public API.
let templatePath = "M4.062 11h2.961c.103-2.204.545-4.218 1.235-5.77.06-.136.123-.269.188-.399A8.007 8.007 0 0 0 4.062 11ZM12 2C6.477 2 2 6.477 2 12s4.477 10 10 10 10-4.477 10-10S17.523 2 12 2Zm0 2c-.227 0-.518.1-.868.432-.354.337-.719.872-1.047 1.61-.561 1.263-.958 2.991-1.06 4.958h5.95c-.102-1.967-.499-3.695-1.06-4.958-.328-.738-.693-1.273-1.047-1.61C12.518 4.099 12.227 4 12 4Zm4.977 7c-.103-2.204-.545-4.218-1.235-5.77a9.78 9.78 0 0 0-.188-.399A8.006 8.006 0 0 1 19.938 11h-2.961Zm-2.003 2H9.026c.101 1.966.498 3.695 1.06 4.958.327.738.692 1.273 1.046 1.61.35.333.641.432.868.432.227 0 .518-.1.868-.432.354-.337.719-.872 1.047-1.61.561-1.263.958-2.991 1.06-4.958Zm.58 6.169c.065-.13.128-.263.188-.399.69-1.552 1.132-3.566 1.235-5.77h2.961a8.006 8.006 0 0 1-4.384 6.169Zm-7.108 0a9.877 9.877 0 0 1-.188-.399c-.69-1.552-1.132-3.566-1.235-5.77H4.062a8.006 8.006 0 0 0 4.384 6.169Z"

let \"LogoImpl" = (props, ref) => {
  let common = Common.useCommonSVGProps(props, None)
  let child = React.jsx(
    Svg.path,
    dict{
      "fill": JsValue.toUnknown(common->fill),
      "fillRule": JsValue.toUnknown("evenodd"),
      "clipRule": JsValue.toUnknown("evenodd"),
      "d": JsValue.toUnknown(templatePath),
    },
  )
  React.jsx(Svg.svg, rootProps(common, ref, child, ~hasGradient=false))
}

let \"IconTemplate_Stroke2_Corner0_Rounded" = React.forwardRef(\"LogoImpl")

let createSinglePathSVG = (options: singlePath) => {
  let path = options.path
  let viewBox = options.viewBox
  let strokeWidth = options.strokeWidth->Option.getOr(0.0)
  let strokeLinecap = options.strokeLinecap->Option.getOr("butt")
  let strokeLinejoin = options.strokeLinejoin->Option.getOr("miter")
  let glyph = options.glyph
  let \"LogoImpl" = (props, ref) => {
    let common = Common.useCommonSVGProps(props, viewBox)
    let paint = common->fill
    let hasStroke = strokeWidth > 0.0
    let child = React.jsx(
      Svg.path,
      dict{
        "fill": JsValue.toUnknown(hasStroke ? "none" : paint),
        "stroke": JsValue.toUnknown(hasStroke ? paint : "none"),
        "strokeWidth": JsValue.toUnknown(strokeWidth),
        "strokeLinecap": JsValue.toUnknown(strokeLinecap),
        "strokeLinejoin": JsValue.toUnknown(strokeLinejoin),
        "fillRule": JsValue.toUnknown("evenodd"),
        "clipRule": JsValue.toUnknown("evenodd"),
        "d": JsValue.toUnknown(path),
      },
    )
    React.jsxs(
      Svg.svg,
      rootProps(common, ref, React.array([common->gradient, child]), ~hasGradient=true),
    )
  }
  let icon = React.forwardRef(\"LogoImpl")
  let dimension = switch viewBox {
  | Some(viewBox) if JsValue.isTruthy(viewBox) => viewBox
  | _ => "0 0 24 24"
  }
  finish(icon, [path], dimension, strokeWidth)
  Nano.withNanoGlyph(icon, {glyph, layered: false})
}

let createMultiPathSVG = (options: multiPath) => {
  let paths = options.paths
  let viewBox = options.viewBox
  let \"LogoImpl" = (props, ref) => {
    let common = Common.useCommonSVGProps(props, viewBox)
    let children = paths->Array.mapWithIndex((path, i) =>
      React.jsxKeyed(
        Svg.path,
        dict{
          "fill": JsValue.toUnknown(common->fill),
          "fillRule": JsValue.toUnknown("evenodd"),
          "clipRule": JsValue.toUnknown("evenodd"),
          "d": JsValue.toUnknown(path),
        },
        ~key=i->Int.toString,
        (),
      )
    )
    React.jsxs(
      Svg.svg,
      rootProps(
        common,
        ref,
        React.array([common->gradient, React.array(children)]),
        ~hasGradient=true,
      ),
    )
  }
  let icon = React.forwardRef(\"LogoImpl")
  let dimension = switch viewBox {
  | Some(viewBox) if JsValue.isTruthy(viewBox) => viewBox
  | _ => "0 0 24 24"
  }
  finish(icon, paths, dimension, 0.0)
  icon
}

let paint = (value, fill) =>
  switch value {
  | Some("currentColor") => Some(fill)
  | other => other
  }

let commonPaint = (fill, stroke, strokeWidth, strokeLinecap, strokeLinejoin, current) =>
  dict{
    "fill": JsValue.toUnknown(paint(fill, current)),
    "stroke": JsValue.toUnknown(paint(stroke, current)),
    "strokeWidth": JsValue.toUnknown(strokeWidth),
    "strokeLinecap": JsValue.toUnknown(strokeLinecap),
    "strokeLinejoin": JsValue.toUnknown(strokeLinejoin),
  }

let renderGenerated = (element, i, current) =>
  switch element {
  | Path({
      d,
      ?fill,
      ?stroke,
      ?strokeWidth,
      ?strokeLinecap,
      ?strokeLinejoin,
      ?fillRule,
      ?clipRule,
    }) =>
    React.jsxKeyed(
      Svg.path,
      dict{
        ...commonPaint(fill, stroke, strokeWidth, strokeLinecap, strokeLinejoin, current),
        "d": JsValue.toUnknown(d),
        "fillRule": JsValue.toUnknown(fillRule),
        "clipRule": JsValue.toUnknown(clipRule),
      },
      ~key=i->Int.toString,
      (),
    )
  | Circle({cx, cy, r, ?fill, ?stroke, ?strokeWidth, ?strokeLinecap, ?strokeLinejoin}) =>
    React.jsxKeyed(
      Svg.circle,
      dict{
        ...commonPaint(fill, stroke, strokeWidth, strokeLinecap, strokeLinejoin, current),
        "cx": JsValue.toUnknown(cx),
        "cy": JsValue.toUnknown(cy),
        "r": JsValue.toUnknown(r),
      },
      ~key=i->Int.toString,
      (),
    )
  | Rect({
      x,
      y,
      width,
      height,
      ?rx,
      ?ry,
      ?fill,
      ?stroke,
      ?strokeWidth,
      ?strokeLinecap,
      ?strokeLinejoin,
    }) =>
    React.jsxKeyed(
      Svg.rect,
      dict{
        ...commonPaint(fill, stroke, strokeWidth, strokeLinecap, strokeLinejoin, current),
        "x": JsValue.toUnknown(x),
        "y": JsValue.toUnknown(y),
        "width": JsValue.toUnknown(width),
        "height": JsValue.toUnknown(height),
        "rx": JsValue.toUnknown(rx),
        "ry": JsValue.toUnknown(ry),
      },
      ~key=i->Int.toString,
      (),
    )
  }

let createSVG = (options: generated) => {
  let elements = options.elements
  let viewBox = options.viewBox
  let glyph = options.glyph
  let \"LogoImpl" = (props, ref) => {
    let common = Common.useCommonSVGProps(props, Some(viewBox))
    let children =
      elements->Array.mapWithIndex((element, i) => renderGenerated(element, i, common->fill))
    React.jsxs(
      Svg.svg,
      rootProps(
        common,
        ref,
        React.array([common->gradient, React.array(children)]),
        ~hasGradient=true,
      ),
    )
  }
  let icon = React.forwardRef(\"LogoImpl")
  let paths = elements->Array.flatMap(element =>
    switch element {
    | Path({d}) => [d]
    | _ => []
    }
  )
  finish(icon, paths, viewBox, 0.0)
  Nano.withNanoGlyph(icon, {glyph, layered: true})
}
