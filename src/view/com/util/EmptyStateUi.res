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
  style?: Bindings.NativeStyle.t,
  hoverStyle?: Bindings.NativeStyle.t,
  hitSlop?: Bindings.NativeEvents.hitSlopInput,
  accessible?: bool,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityRole?: string,
  accessibilityState?: Bindings.NativeEvents.accessibilityState,
  accessibilityValue?: Bindings.NativeEvents.accessibilityValue,
  accessibilityActions?: array<Bindings.NativeEvents.accessibilityActionInfo>,
  onAccessibilityAction?: Bindings.NativeEvents.accessibilityActionEvent => unit,
  onAccessibilityEscape?: unit => unit,
  onHoverIn?: ReactEvent.Mouse.t => unit,
  onHoverOut?: ReactEvent.Mouse.t => unit,
  onFocus?: Bindings.NativeEvents.focusEvent => unit,
  onBlur?: Bindings.NativeEvents.focusEvent => unit,
  tabIndex?: int,
  @as("PressableComponent") pressableComponent?: Bindings.NativeControls.pressableComponent,
}
