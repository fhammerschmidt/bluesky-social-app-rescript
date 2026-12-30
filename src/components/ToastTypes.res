type kind = [#default | #success | #error | #warning | #info]
type children = {children: React.element}
type configProps = {id: string, @as("type") kind: kind, children: React.element}
type iconProps = {icon?: TEMPLATE.icon}

type actionProps = {
  ...Button.pressable,
  label: string,
  style?: NativeStyle.t,
  hoverStyle?: NativeStyle.t,
  @as("PressableComponent") pressableComponent?: React.component<Button.pressRender>,
  ref?: ReactRef.t<NativeView.node>,
  children: React.element,
}

type options = {
  @as("type") kind?: kind,
  duration?: float,
  dismissible?: bool,
  promiseOptions?: Sonner.promiseOptions,
  onDismiss?: unit => unit,
  onPress?: unit => unit,
  onAutoClose?: unit => unit,
}

type icons = {
  default: TEMPLATE.icon,
  success: TEMPLATE.icon,
  error: TEMPLATE.icon,
  warning: TEMPLATE.icon,
  info: TEMPLATE.icon,
}

type outletProps = {}
