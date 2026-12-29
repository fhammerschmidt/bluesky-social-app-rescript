type nativeControl = {
  isOpen: bool,
  @as("open") open_: ContextMenuContext.mode => unit,
}

@unboxed
type absentHostValue = | @as(null) Absent

type nativeTriggerHostProps = {
  ref: absentHostValue,
  onPress: absentHostValue,
  onFocus: absentHostValue,
  onBlur: absentHostValue,
  onPressIn: absentHostValue,
  onPressOut: absentHostValue,
  accessibilityHint: absentHostValue,
  accessibilityLabel: string,
  accessibilityRole: absentHostValue,
}

@tag("IS_NATIVE")
type triggerChild =
  | @as(true)
  Native({
      control: nativeControl,
      state: MenuTypes.state,
      props: nativeTriggerHostProps,
    })
  | @as(false)
  Web({
      control: DialogTypes.control,
      state: MenuTypes.state,
      props: MenuTypes.webTriggerHostProps,
    })

type triggerProps = {
  children: triggerChild => React.element,
  label: string,
  contentLabel: string,
  hint?: string,
  role?: string,
  style?: NativeStyle.t,
  onTap?: unit => unit,
  swipeGesture?: GestureHandler.panGesture,
}

type auxiliaryProps = {
  children?: React.element,
  align?: ContextMenuContext.alignment,
  style?: NativeStyle.t,
}

type outerProps = {
  children: React.element,
  label?: string,
  align?: ContextMenuContext.alignment,
  style?: NativeStyle.t,
  onCloseAutoFocus?: NativeWeb.focusEvent => unit,
}

type itemProps = {
  children?: ReactElements.RenderChild.t<bool>,
  label: string,
  unstyled?: bool,
  style?: NativeStyle.t,
  onPress: NativePressable.optionalPress,
  position?: ContextMenuContext.measurement,
  destructive?: bool,
  disabled?: bool,
  href?: string,
  testID?: string,
  onPressIn?: NativeEvents.gestureResponderEvent => unit,
  onPressOut?: NativeEvents.gestureResponderEvent => unit,
  onLongPress?: NativeEvents.gestureResponderEvent => unit,
  accessibilityRole?: string,
  accessibilityHint?: string,
  accessibilityState?: NativeEvents.accessibilityState,
  accessible?: bool,
  hitSlop?: NativeEvents.hitSlopInput,
}
