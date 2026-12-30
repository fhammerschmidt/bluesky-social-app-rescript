type props = {
  fallbackStyle?: NativeStyle.t,
  style?: NativeStyle.t,
  isInteractive?: bool,
  glassEffectStyle?: ExpoGlassEffect.effectStyle,
  tintColor?: string,
  colorScheme?: ExpoGlassEffect.colorScheme,
  pointerEvents?: [#none | #"box-none" | #auto],
  children?: React.element,
  testID?: string,
}

let isGlassAvailable =
  ExpoGlassEffect.isLiquidGlassAvailable() && ExpoGlassEffect.isGlassEffectAPIAvailable()

module Inner = {
  @react.componentWithProps
  let make = (props: props) => {
    let rest = JsObject.omitBabelRest(props, ["fallbackStyle"])
    let theme = RescriptUi.useTheme()
    React.jsx(ExpoGlassEffect.raw, dict{"colorScheme": JsValue.toUnknown(theme.scheme), ...rest})
  }
}

module Fallback = {
  @react.componentWithProps
  let make = (props: props) => {
    let {?fallbackStyle, ?style} = props
    let rest = JsObject.omitBabelRest(props, ["fallbackStyle", "style"])
    React.jsx(
      NativeView.raw,
      dict{
        "style": JsValue.toUnknown(
          NativeStyle.Array([
            fallbackStyle->Option.getOr(NativeStyle.Undefined),
            style->Option.getOr(NativeStyle.Undefined),
          ]),
        ),
        ...rest,
      },
    )
  }
}

// Liquid glass cannot render under zero opacity. Begin parent animations at
// non-zero opacity; use fallbackStyle for ordinary View fallback appearance.
let make = isGlassAvailable ? Inner.make : Fallback.make

let \"GlassView" = make
let \"IS_GLASS_AVAILABLE" = isGlassAvailable
