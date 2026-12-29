module Style = NativeStyle

let defaultTargetScale = AppEnv.isNative || AppEnv.isWebTouchDevice ? 0.98 : 1.
let animatedPressable = Reanimated.createAnimatedComponent(NativePressable.Scale.make)

type props = {
  targetScale?: float,
  children?: React.element,
  style?: Style.t,
  onPressIn?: NativeEvents.gestureResponderEvent => unit,
  onPressOut?: NativeEvents.gestureResponderEvent => unit,
  onPress?: NativeEvents.gestureResponderEvent => unit,
  onLongPress?: NativeEvents.gestureResponderEvent => unit,
  onPointerEnter?: unit => unit,
  onPointerLeave?: unit => unit,
  accessible?: bool,
  accessibilityRole?: string,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityLargeContentTitle?: string,
  accessibilityShowsLargeContentViewer?: bool,
  accessibilityState?: NativeEvents.accessibilityState,
  testID?: string,
  disabled?: bool,
  hitSlop?: NativeEvents.hitSlopInput,
  ref?: ReactRef.t<NativeView.node>,
}

@react.componentWithProps
let make = (props: props) => {
  let {?targetScale, ?children, ?style, ?onPressIn, ?onPressOut} = props
  let targetScale = targetScale->Option.getOr(defaultTargetScale)
  let rest = JsObject.omitBabelRest(
    props,
    ["targetScale", "children", "style", "onPressIn", "onPressOut"],
  )
  let reducedMotion = Reanimated.useReducedMotion()
  let scale = Reanimated.useSharedValue(1.)
  let animatedStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"transform": JsValue.toUnknown([{"scale": Reanimated.get(scale)}])},
  ))
  let onPressIn = event => {
    onPressIn->Option.forEach(callback => callback(event))
    Reanimated.cancelAnimation(scale)
    Reanimated.set(scale, Reanimated.withTimingValue(targetScale, {duration: 100.}))
    ()
  }
  let onPressOut = event => {
    onPressOut->Option.forEach(callback => callback(event))
    Reanimated.cancelAnimation(scale)
    Reanimated.set(scale, Reanimated.withTimingValue(1., {duration: 100.}))
    ()
  }
  React.jsx(
    animatedPressable,
    NativePressable.Scale.renderProps(
      {
        accessibilityRole: #button,
        onPressIn,
        onPressOut,
        style: Style.Array([
          reducedMotion ? Style.False : animatedStyle,
          style->Option.getOr(Style.Undefined),
        ]),
      },
      rest,
      {children: children->Option.getUnsafe},
    ),
  )
}

let \"PressableScale" = make
