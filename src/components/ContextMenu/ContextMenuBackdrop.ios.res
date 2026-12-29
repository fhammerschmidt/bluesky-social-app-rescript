module Style = NativeStyle
module Ui = RescriptUi

type props = {
  animation: Reanimated.sharedValue<float>,
  intensity?: float,
  onPress?: unit => unit,
}

let animatedBlurView = Reanimated.createAnimatedComponent(ExpoBlur.AnimatedContent.make)

module AnimatedBlurView = {
  let make = animatedBlurView
}

module Blurred = {
  @react.componentWithProps
  let make = ({animation, ?intensity, ?onPress}: props) => {
    let {translate} = Lingui.useLingui()
    let intensity = intensity->Option.getOr(50.0)
    let interpolate = Reanimated.interpolateClampedValue
    let animatedProps = Reanimated.useAnimatedProps(@directive(
      "'worklet'"
    ) (): ExpoBlur.intensity => {
      intensity: interpolate(animation->Reanimated.get, [0.0, 1.0], [0.0, intensity], #clamp),
    })
    <AnimatedBlurView
      animatedProps style={Style.Array([Ui.absolute, Ui.inset0])} tint=#systemMaterialDark
    >
      <NativePressable.BackdropAction
        style=Ui.flex1
        accessibilityLabel={translate(Lingui.msgTag`Close menu`)}
        accessibilityHint={translate(Lingui.msgTag`Tap to close context menu`)}
        ?onPress
      />
    </AnimatedBlurView>
  }
}

module Opacity = {
  @react.componentWithProps
  let make = ({animation, ?onPress}: props) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let interpolate = Reanimated.interpolateClampedValue
    let animatedStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{
        "opacity": JsValue.toUnknown(
          interpolate(animation->Reanimated.get, [0.0, 1.0], [0.0, 0.05], #clamp),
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
}

@react.componentWithProps
let make = (props: props) =>
  switch ContextMenuContext.useContextMenuContext().mode {
  | #full => <Blurred {...props} />
  | #"auxiliary-only" => <Opacity {...props} />
  }

let \"Backdrop" = make
