module Style = NativeStyle
module Ui = RescriptUi

type props = {
  animation: Reanimated.sharedValue<float>,
  intensity?: float,
  onPress?: unit => unit,
}

@react.componentWithProps
let make = ({animation, ?intensity, ?onPress}: props) => {
  let theme = Ui.useTheme()
  let {translate} = Lingui.useLingui()
  let {mode} = ContextMenuContext.useContextMenuContext()
  let target = switch mode {
  | #"auxiliary-only" => 0.05
  | #full => intensity->Option.getOr(50.0) / 100.0
  }
  let interpolate = Reanimated.interpolateClampedValue
  let animatedStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "opacity": JsValue.toUnknown(
        interpolate(animation->Reanimated.get, [0.0, 1.0], [0.0, target], #clamp),
      ),
    },
  ))
  <Reanimated.StyledView
    style={Style.Array([
      Ui.absolute,
      Ui.inset0,
      Style.Object(theme.atoms->Ui.bgContrast975),
      animatedStyle,
    ])}
  >
    <NativePressable.BackdropAction
      style=Ui.flex1
      accessibilityLabel={translate(Lingui.msgTag`Close menu`)}
      accessibilityHint={translate(Lingui.msgTag`Tap to close context menu`)}
      ?onPress
    />
  </Reanimated.StyledView>
}

let \"Backdrop" = make
