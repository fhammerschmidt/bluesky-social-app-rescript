type icon = React.component<NativeSvg.props>
type glyphOptions = {glyph: option<string>, layered: bool}

@module("#/components/icons/common")
external sizes: dict<float> = "sizes"

let iconSets = dict{
  "ui": NativeNanoIcons.createIconSet(GlyphMaps.glyphMaps->Dict.getUnsafe("ui")),
  "brands": NativeNanoIcons.createIconSet(GlyphMaps.glyphMaps->Dict.getUnsafe("brands")),
  "community": NativeNanoIcons.createIconSet(GlyphMaps.glyphMaps->Dict.getUnsafe("community")),
}

let missingFonts = Set.make()
let missingFontListeners = Set.make()

// An older dev client or per-PR OTA update can be missing a bundled font.
if AppEnv.isInternal {
  NativeNanoIcons.addFontIntegrityListener((issue, status) => {
    switch status {
    | #found =>
      missingFonts->Set.add(issue.family)->ignore
      Console.warn(
        `Icon font "${issue.fontFamily}" doesn't match this dev client, so its icons render with react-native-svg. Rebuild the dev client to render them as glyphs.`,
      )
    | #resolved => missingFonts->Set.delete(issue.family)->ignore
    }
    for listener of missingFontListeners->Set.asIterable {
      listener()
    }
  })->ignore
}

let subscribeToMissingFonts = listener => {
  missingFontListeners->Set.add(listener)->ignore
  () => missingFontListeners->Set.delete(listener)->ignore
}

let useIsFontMissingInternal = family =>
  React.useSyncExternalStore(~subscribe=subscribeToMissingFonts, ~getSnapshot=() =>
    missingFonts->Set.has(family)
  )

let useIsFontMissingProduction = _family => false

let useIsFontMissing = AppEnv.isInternal ? useIsFontMissingInternal : useIsFontMissingProduction

let reportedFallbacks = Set.make()

let warnFallback = (name, prop) => {
  let key = `${name}:${prop}`
  if !(reportedFallbacks->Set.has(key)) {
    reportedFallbacks->Set.add(key)->ignore
    Console.warn(
      name ++
      " renders with react-native-svg instead of its font glyph because of the `" ++
      prop ++ "` prop. Avoid this prop on icons, or extend `withNanoGlyph` to support it.",
    )
  }
}

@val external dev: bool = "__DEV__"
@get external fill: NativeSvg.props => unknown = "fill"
@get external size: NativeSvg.props => option<string> = "size"
@get external width: NativeSvg.props => unknown = "width"
@get external height: NativeSvg.props => option<unknown> = "height"
@get external style: NativeSvg.props => NativeStyle.t = "style"
@get external testId: NativeSvg.props => option<string> = "testID"
@get external gradient: NativeSvg.props => option<string> = "gradient"
@get external svgPaths: icon => array<string> = "svgPaths"
@get external svgViewBox: icon => string = "svgViewBox"
@get external svgStrokeWidth: icon => float = "svgStrokeWidth"
@set external setSvgPaths: (icon, array<string>) => unit = "svgPaths"
@set external setSvgViewBox: (icon, string) => unit = "svgViewBox"
@set external setSvgStrokeWidth: (icon, float) => unit = "svgStrokeWidth"
@set external setGlyph: (icon, string) => unit = "glyph"

let withNanoGlyph = (svgIcon, {glyph, layered}) => {
  switch glyph {
  | None | Some("") => svgIcon
  | Some(name) =>
    let iconSet =
      GlyphMaps.glyphMaps
      ->Dict.keysToArray
      ->Array.find(set => JsObject.hasProperty((GlyphMaps.glyphMaps->Dict.getUnsafe(set)).i, name))
      ->Option.getUnsafe
    let nanoIconSet = iconSets->Dict.getUnsafe(iconSet)
    let glyphMap = GlyphMaps.glyphMaps->Dict.getUnsafe(iconSet)
    let fontFamily = glyphMap.m.f
    let (_, glyphLayers) = glyphMap.i->Dict.getUnsafe(name)
    let layers = glyphLayers->Array.map(layer => {
      let (_, color) = layer
      color
    })
    // The SVG contract is deliberately open: props a glyph can't represent
    // are forwarded unchanged to the original SVG, along with its native ref.
    let \"NanoIcon" = (props, ref) => {
      let theme = RescriptUi.useTheme()
      let fontMissing = useIsFontMissing(fontFamily)
      let fill = fill(props)
      let size = size(props)
      let style = style(props)
      let width = width(props)
      let height = height(props)
      let testID = testId(props)
      let gradient = gradient(props)
      let rest = JsObject.omitBabelRestDict(
        props,
        ["fill", "size", "style", "width", "height", "testID", "gradient", "aria-hidden"],
      )
      let resolvedSize = JsValue.toNumberValue(
        if JsValue.isTruthy(size) {
          sizes->Dict.getUnsafe(Option.getUnsafe(size))->JsValue.toUnknown
        } else if JsValue.isTruthy(width) {
          width
        } else {
          sizes->Dict.getUnsafe("md")->JsValue.toUnknown
        },
      )
      if JsValue.isTruthy(gradient) || fontMissing {
        React.jsx(svgIcon, dict{...props, "ref": JsValue.toUnknown(ref)})
      } else {
        let unsupported = switch ref {
        | ReactRef.Null | Undefined =>
          switch height {
          | Some(height) if JsValue.toNumberValue(height) != resolvedSize => Some("height")
          | _ => rest->Dict.keysToArray->Array.find(key => rest->Dict.get(key)->Option.isSome)
          }
        | _ => Some("ref")
        }
        switch unsupported {
        | Some(prop) =>
          if dev {
            warnFallback(name, prop)
          }
          React.jsx(svgIcon, dict{...props, "ref": JsValue.toUnknown(ref)})
        | None =>
          let resolvedFill = if JsValue.isTruthy(fill) {
            fill
          } else {
            switch NativeApi.StyleSheet.flatten(style)->Option.flatMap(NativeStyle.colorValue) {
            | Some(color) if JsValue.isTruthy(color) => color
            | _ => JsValue.toUnknown(theme.palette.primary_500)
            }
          }
          let color = if layered {
            layers
            ->Array.map(color => color == "currentColor" ? resolvedFill : JsValue.toUnknown(color))
            ->JsValue.toUnknown
          } else {
            resolvedFill
          }
          React.jsx(
            nanoIconSet,
            {
              name,
              size: resolvedSize,
              color,
              style,
              testID,
              allowFontScaling: false,
            },
          )
        }
      }
    }
    let icon = ReactState.forwardRefWithRefs(\"NanoIcon")
    setSvgPaths(icon, svgPaths(svgIcon))
    setSvgViewBox(icon, svgViewBox(svgIcon))
    setSvgStrokeWidth(icon, svgStrokeWidth(svgIcon))
    setGlyph(icon, name)
    icon
  }
}
