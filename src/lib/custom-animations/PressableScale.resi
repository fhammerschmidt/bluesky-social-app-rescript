type props = {
  targetScale?: float,
  children?: React.element,
  style?: NativeStyle.t,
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

let make: React.component<props>
let \"PressableScale": React.component<props>
