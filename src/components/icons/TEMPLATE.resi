type iconProps = NativeSvg.props
type icon = React.component<iconProps>

// Generated icons accept open SVG props. A sized icon selects a typed subset
// of that existing JS object contract without changing the component identity.
type size = [#"2xs" | #xs | #sm | #md | #lg | #xl | #"2xl" | #"3xl" | #"4xl"]
type sizedProps = {size: size, fill: string}
external sized: icon => React.component<sizedProps> = "%identity"
@get external glyph: icon => option<string> = "glyph"

type dimensions = {width: float, height: float}
let useIconDimensions: iconProps => dimensions
@get external iconStyle: iconProps => NativeStyle.t = "style"
let withIconStyle: (iconProps, NativeStyle.t) => iconProps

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

let \"IconTemplate_Stroke2_Corner0_Rounded": icon
let createSinglePathSVG: singlePath => icon
let createMultiPathSVG: multiPath => icon
let createSVG: generated => icon

@get external svgPaths: icon => array<string> = "svgPaths"
