// The React Native wrapper forwards the original open native props, including
// platform-only properties that this component does not interpret.
type props = {
  accessibilityRole?: [#button | #link],
  accessibilityLabel?: string,
  accessibilityHint?: string,
  testID?: string,
  hitSlop?: NativeEvents.hitSlop,
  onPress?: NativeEvents.gestureResponderEvent => unit,
  style?: NativePressable.styleInput,
  children?: React.element,
}

@react.componentWithProps
let make = (props: props) => {
  let {?children, ?style} = props
  let rest = JsObject.omitBabelRest(props, ["children", "style"])
  React.jsx(
    NativePressable.raw,
    ObjectSpread.copyUpdate(rest, () => {"style": style, "children": children}),
  )
}

let \"Pressable" = make
