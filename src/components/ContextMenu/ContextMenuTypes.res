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
