module Style = NativeStyle
module Animated = Reanimated

let gradient = Animated.createAnimatedComponent(ExpoLinearGradient.Simple.make)
@module("#/env") external isIos: bool = "IS_IOS"

let shadowStyle = topInset => Style.Object(
  dict{
    "height": JsValue.toUnknown(topInset),
    "top": JsValue.toUnknown(0),
    "left": JsValue.toUnknown(0),
    "right": JsValue.toUnknown(0),
  },
)

type innerProps = {scrollY: Animated.sharedValue<float>}

let inner = React.component(({scrollY}: innerProps) => {
  let {top: topInset} = NativeSafeArea.useInsets()
  let translateY = Animated.useDerivedValue(@directive("'worklet'") () =>
    Math.min(0., scrollY->Animated.get)
  )
  let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "transform": JsValue.toUnknown([{"translateY": translateY->Animated.getDerived}]),
    },
  ))
  React.jsx(
    gradient,
    {
      colors: ["rgba(0,0,0,0.5)", "rgba(0,0,0,0)"],
      style: Style.Array([
        animatedStyle,
        RescriptUi.absolute,
        RescriptUi.z10,
        shadowStyle(topInset),
      ]),
    },
  )
})

@react.component
let make = () => {
  let {top: topInset} = NativeSafeArea.useInsets()
  let pagerContext = PagerHeaderContext.usePagerHeaderContext()
  switch pagerContext {
  | Null.Value({scrollY}) if isIos => React.jsx(inner, {scrollY: scrollY})
  | _ =>
    <ExpoLinearGradient.Simple
      colors={["rgba(0,0,0,0.5)", "rgba(0,0,0,0)"]}
      style={Style.Array([RescriptUi.absolute, RescriptUi.z10, shadowStyle(topInset)])}
    />
  }
}

let \"StatusBarShadow" = make
