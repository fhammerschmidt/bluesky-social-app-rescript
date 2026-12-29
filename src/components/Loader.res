module Style = NativeStyle
module Ui = RescriptUi

type props = TEMPLATE.iconProps

@react.componentWithProps
let make = (props: props) => {
  let theme = Ui.useTheme()
  let {width, height} = TEMPLATE.useIconDimensions(props)
  let rotation = Reanimated.useSharedValue(0.0)
  let animatedStyles = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "transform": JsValue.toUnknown([
        {"rotate": `${Float.toString(rotation->Reanimated.get)}deg`},
      ]),
    },
  ))
  React.useEffect1(() => {
    rotation->Reanimated.set(
      Reanimated.withRepeatValue(
        Reanimated.withTimingEasing(360.0, {duration: 500.0, easing: Reanimated.linear}),
        -1,
      ),
    )
    None
  }, [rotation])
  <Reanimated.View
    style={Style.Array([
      Ui.relative,
      Ui.justifyCenter,
      Ui.alignCenter,
      Style.Object(dict{"width": JsValue.toUnknown(width), "height": JsValue.toUnknown(height)}),
      animatedStyles,
    ])}
  >
    {React.jsx(
      SvgIconLoader.\"Loader_Stroke2_Corner0_Rounded",
      TEMPLATE.withIconStyle(
        props,
        Style.Array([
          Ui.absolute,
          Ui.inset0,
          Style.Object(theme.atoms.text_contrast_high),
          TEMPLATE.iconStyle(props),
        ]),
      ),
    )}
  </Reanimated.View>
}

let \"Loader" = make
