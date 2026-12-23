module Animated = Bindings.Reanimated
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
type props = {onPress: option<unit => unit>}
type haptics = {tap: unit => unit}
type scaleTransform = {scale: float}
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@module("#/env") external isWeb: bool = "IS_WEB"

let animatedPressable = Animated.createAnimatedPressable(Animated.pressable)

let \"NewMessagesPill" = (props: props) => {
  let onPressInner = props.onPress
  let t = Ui.useTheme()
  let tap = useHaptics().tap
  let {bottom: bottomInset} = Bindings.NativeSafeArea.useInsets()
  let scale = Animated.useSharedValue(1.0)
  let onPressIn = React.useCallback1(() => {
    if !isWeb {
      scale->Animated.set(Animated.withTimingValue(1.075, {duration: 100.0}))
    }
  }, [scale])
  let onPressOut = React.useCallback1(() => {
    if !isWeb {
      scale->Animated.set(Animated.withTimingValue(1.0, {duration: 100.0}))
    }
  }, [scale])
  let onPress = React.useCallback2(() => {
    Animated.scheduleOnRN(tap)
    onPressInner->Option.forEach(f => f())
  }, (onPressInner, tap))
  let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"transform": JsValue.toUnknown([{scale: scale->Animated.get}])},
  ))
  <View
    style={Style.Array([
      Ui.absolute,
      Ui.wFull,
      Ui.z10,
      Ui.alignCenter,
      Style.Object(
        dict{
          "bottom": JsValue.toUnknown(bottomInset +. 70.0),
          "pointerEvents": JsValue.toUnknown("box-none"),
        },
      ),
    ])}
  >
    {React.jsx(
      animatedPressable,
      {
        style: Style.Array([
          Ui.alignCenter,
          Ui.justifyCenter,
          Ui.roundedFull,
          Ui.shadowSm,
          Ui.border,
          Style.Object(t.atoms.bg),
          Style.Object(t.atoms.border_contrast_low),
          Style.Object(
            dict{
              "height": JsValue.toUnknown(40.0),
              "width": JsValue.toUnknown(40.0),
              "alignItems": JsValue.toUnknown("center"),
              "pointerEvents": JsValue.toUnknown("box-only"),
            },
          ),
          animatedStyle,
        ]),
        entering: ScaleAndFade.\"ScaleAndFadeIn",
        exiting: ScaleAndFade.\"ScaleAndFadeOut",
        onPress,
        onPressIn,
        onPressOut,
        children: React.jsx(
          SvgIconArrow.\"ArrowBottom_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("md"),
            "style": JsValue.toUnknown(Style.Array([Style.Object(t.atoms.text)])),
          },
        ),
      },
    )}
  </View>
}

let \"NewMessagesPill" = React.component(\"NewMessagesPill")
