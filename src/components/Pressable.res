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

// Same open native-prop wrapper and function identity, with the original
// legacy form's native render-child and gesture/async callback contract.
type legacyFormProps = {
  style: NativePressable.styleInput,
  onPress: NativeEvents.gestureResponderEvent => promise<unit>,
  disabled: bool,
  testID: option<string>,
  accessibilityRole: [#button],
  accessibilityLabel: option<string>,
  accessibilityHint: option<string>,
  accessibilityLabelledBy: option<string>,
  onAccessibilityEscape: option<unit => unit>,
  children: unit => React.element,
}

module LegacyForm = {
  external withLegacyFormProps: React.component<props> => React.component<legacyFormProps> =
    "%identity"

  let make = withLegacyFormProps(make)
}
