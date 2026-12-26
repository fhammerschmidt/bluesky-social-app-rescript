type buttonContext = {
  hovered: bool,
  focused: bool,
  pressed: bool,
  disabled: bool,
  interacting: bool,
  variant?: [#solid | #outline | #ghost],
  color?: [
    | #primary
    | #secondary
    | #secondary_inverted
    | #negative
    | #primary_subtle
    | #negative_subtle
  ],
  size?: [#tiny | #small | #medium | #large],
  shape?: [#round | #square | #rectangular | #default],
}

type props = {
  ref?: ReactRef.t<NativeView.node>,
  onPress?: NativeEvents.gestureResponderEvent => unknown,
  onLongPress?: NativeEvents.gestureResponderEvent => unknown,
  children: ReactElements.RenderChild.t<buttonContext>,
  big?: bool,
  active?: bool,
  activeColor?: string,
  color?: string,
  hitSlop?: NativeEvents.insets,
  label: string,
  testID?: string,
  disabled?: bool,
  style?: NativeStyle.t,
  hoverStyle?: NativeStyle.t,
}

type iconProps = {
  icon: TEMPLATE.icon,
  style?: NativeStyle.t,
  fill?: string,
  width?: float,
  height?: float,
}

type textProps = {style?: NativeStyle.t, children?: React.element, testID?: string}

let \"DEFAULT_HITSLOP": NativeEvents.hitSlop
let \"PostControlButton": React.component<props>
let make: React.component<props>
let \"PostControlButtonIcon": React.component<iconProps>
let \"PostControlButtonText": React.component<textProps>
