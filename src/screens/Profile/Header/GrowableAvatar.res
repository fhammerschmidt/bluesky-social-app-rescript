module Animated = Reanimated
module Style = NativeStyle
@module("#/env") external isIos: bool = "IS_IOS"

type props = {children: React.element, style?: Style.t}

type innerProps = {
  scrollY: Animated.sharedValue<float>,
  children: React.element,
  style: option<Style.t>,
}

let inner = React.component(({scrollY, children, style}: innerProps) => {
  let interpolate = Animated.interpolateOptionsValue
  let \"Extrapolation" = Animated.extrapolation
  let scale = Animated.useDerivedValue(@directive("'worklet'") () =>
    interpolate(
      scrollY->Animated.get,
      [-150., 0.],
      [1.2, 1.],
      Animated.Right({extrapolateRight: \"Extrapolation".clamp}),
    )
  )
  let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"transform": JsValue.toUnknown([{"scale": scale->Animated.getDerived}])},
  ))
  <Animated.StyledView
    style={Style.Array([
      style->Option.getOr(Style.Undefined),
      Style.Object(dict{"transformOrigin": JsValue.toUnknown("bottom left")}),
      animatedStyle,
    ])}
  >
    {children}
  </Animated.StyledView>
})

let make = React.component(({children, ?style}: props) =>
  switch PagerHeaderContext.usePagerHeaderContext() {
  | Null.Value({scrollY}) if isIos => React.jsx(inner, {scrollY, children, style})
  | _ => <NativeView style=?style>{children}</NativeView>
  }
)

let \"GrowableAvatar" = make
