@module("#/alf") external useTheme: unit => AlfSdk.theme = "useTheme"

let sizes = dict{
  "2xs": 8.,
  "xs": 12.,
  "sm": 16.,
  "md": 20.,
  "lg": 24.,
  "xl": 28.,
  "2xl": 32.,
  "3xl": 48.,
  "4xl": 64.,
}

type gradient = {values: array<(float, string)>, hover_value: string}
@module("#/alf") @scope("tokens") external gradients: dict<gradient> = "gradients"

@get external fill: NativeSvg.props => unknown = "fill"
@get external size: NativeSvg.props => option<string> = "size"
@get external gradient: NativeSvg.props => option<string> = "gradient"
@get external viewBox: NativeSvg.props => option<string> = "viewBox"
@get external width: NativeSvg.props => option<unknown> = "width"
@get external height: NativeSvg.props => option<unknown> = "height"
@get external style: NativeSvg.props => NativeStyle.t = "style"

// Original React Compiler refreshes gradient IDs on every render, while
// caching ordinary SVG props for unchanged inputs. Do not memoize ID creation.
let useCommonSVGProps =
  @directive("'use no memo'") (props, defaultViewBox) => {
    let theme = useTheme()
    let fill = fill(props)
    let size = size(props)
    let gradient = gradient(props)
    let viewBox = viewBox(props)->Option.getOr(defaultViewBox->Option.getOr("0 0 24 24"))
    let width = width(props)
    let height = height(props)
    let rest = JsObject.omitBabelRestDict(
      props,
      ["fill", "size", "gradient", "viewBox", "width", "height"],
    )
    let style = NativeApi.StyleSheet.flatten(style(rest))
    let bounds =
      viewBox
      ->String.trim
      ->String.splitByRegExp(/[\s,]+/)
      ->Array.map(value => JsValue.toNumberValue(JsValue.toUnknown(value)))
    let ratio = if (
      bounds->Array.length == 4 &&
      bounds->Array.every(value => JsValue.isFiniteNumber(value)) &&
      bounds->Array.getUnsafe(2) > 0. &&
      bounds->Array.getUnsafe(3) > 0.
    ) {
      bounds->Array.getUnsafe(2) / bounds->Array.getUnsafe(3)
    } else {
      1.
    }
    let resolvedWidth = if JsValue.isTruthy(size) {
      sizes->Dict.getUnsafe(Option.getUnsafe(size))
    } else {
      switch (width, height) {
      | (Some(width), _) => JsValue.toNumberValue(width)
      | (_, Some(height)) => JsValue.toNumberValue(height) * ratio
      | _ => sizes->Dict.getUnsafe("md")
      }
    }
    let resolvedHeight = switch height {
    | Some(height) if !JsValue.isTruthy(size) => JsValue.toNumberValue(height)
    | _ => resolvedWidth / ratio
    }
    let resolvedFill = if JsValue.isTruthy(fill) {
      fill
    } else {
      switch style->Option.flatMap(NativeStyle.colorValue) {
      | Some(color) if JsValue.isTruthy(color) => color
      | _ => JsValue.toUnknown(theme.palette.primary_500)
      }
    }
    let (resolvedFill, gradientDef) = switch gradient {
    | Some(gradient) if gradient != "" =>
      switch gradients->Dict.get(gradient) {
      | Some(config) =>
        let id = gradient ++ "_" ++ Nanoid.nonSecure()
        let definition =
          <NativeSvg.Defs>
            <NativeSvg.LinearGradient
              id x1="0" y1="0" x2="100%" y2="0" gradientTransform="rotate(45)"
            >
              {config.values
              ->Array.map(entry => {
                let (stop, fill) = entry
                <NativeSvg.Stop
                  key={Float.toString(stop)} offset={NativeSvg.Number(stop)} stopColor=fill
                />
              })
              ->React.array}
            </NativeSvg.LinearGradient>
          </NativeSvg.Defs>
        (JsValue.toUnknown(`url(#${id})`), Null.fromOption(Some(definition)))
      | None => (resolvedFill, Null.null)
      }
    | _ => (resolvedFill, Null.null)
    }
    // The actual SVG accepts arbitrary foreign props; the explicit fields and
    // open remainder match the original JS contract (including raw style).
    React.useMemo6(() =>
      dict{
        "fill": resolvedFill,
        "width": JsValue.toUnknown(resolvedWidth),
        "height": JsValue.toUnknown(resolvedHeight),
        "viewBox": JsValue.toUnknown(viewBox),
        "style": JsValue.toUnknown(style),
        "gradient": JsValue.toUnknown(gradientDef),
        ...rest,
      }
    , (props, resolvedFill, resolvedWidth, resolvedHeight, viewBox, gradientDef))
  }
