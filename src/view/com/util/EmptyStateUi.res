// React components (including forwardRef objects) and elements can both be
// opaque JS objects. The actual EmptyState decides how to render the icon;
// preserve the original value rather than tagging or inspecting it here.
type icon
external componentIcon: React.component<'props> => icon = "%identity"
external elementIcon: React.element => icon = "%identity"

// The ReScript construction surface for EmptyStateButtonProps. The original
// ButtonProps are open at the JS boundary; forward the entire supplied record
// unchanged (including additional native/accessibility fields from TS).
type button<'onPress> = {
  label: string,
  text: string,
  icon?: TEMPLATE.icon,
  onPress?: 'onPress,
  onLongPress?: 'onPress,
  onPressIn?: 'onPress,
  onPressOut?: 'onPress,
  color?: [
    | #primary
    | #secondary
    | #secondary_inverted
    | #negative
    | #primary_subtle
    | #negative_subtle
  ],
  size?: [#tiny | #small | #medium | #large],
  variant?: [#solid | #outline | #ghost],
  shape?: [#round | #square | #rectangular | #default],
  disabled?: bool,
  testID?: string,
  style?: NativeStyle.t,
  hoverStyle?: NativeStyle.t,
  hitSlop?: NativeEvents.hitSlopInput,
  accessible?: bool,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityRole?: string,
  accessibilityState?: NativeEvents.accessibilityState,
  accessibilityValue?: NativeEvents.accessibilityValue,
  accessibilityActions?: array<NativeEvents.accessibilityActionInfo>,
  onAccessibilityAction?: NativeEvents.accessibilityActionEvent => unit,
  onAccessibilityEscape?: unit => unit,
  onHoverIn?: ReactEvent.Mouse.t => unit,
  onHoverOut?: ReactEvent.Mouse.t => unit,
  onFocus?: NativeEvents.focusEvent => unit,
  onBlur?: NativeEvents.focusEvent => unit,
  tabIndex?: int,
  @as("PressableComponent") pressableComponent?: NativeControls.pressableComponent,
}

type props<'onPress> = {
  testID?: string,
  icon?: Null.t<icon>,
  iconSize?: [#xs | #sm | #md | #lg | #xl | #"2xl" | #"3xl" | #"4xl"],
  iconColor?: string,
  message: string,
  style?: NativeStyle.t,
  textStyle?: NativeStyle.t,
  button?: button<'onPress>,
}

module View = {
  @module("#/view/com/util/EmptyState")
  external make: React.component<props<'onPress>> = "EmptyState"
}
