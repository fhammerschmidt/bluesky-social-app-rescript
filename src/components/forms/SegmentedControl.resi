type kind = [#tabs | #radio]
type size = [#small | #large]

type rootProps = {
  label: string,
  @as("type") kind?: kind,
  size?: size,
  value: string,
  onChange: string => unit,
  children: React.element,
  style?: NativeStyle.t,
  accessibilityHint?: string,
}

type itemProps = {
  value: string,
  children: React.element,
  label: string,
  style?: NativeStyle.t,
  onPress?: RescriptUi.gestureEvent => unit,
  testID?: string,
  disabled?: bool,
  accessibilityHint?: string,
}

type itemTextProps = {
  style?: NativeStyle.t,
  children?: React.element,
  numberOfLines?: float,
  testID?: string,
  emoji?: bool,
}

type itemIconProps = {icon: TEMPLATE.icon}
let \"Root": React.component<rootProps>
let \"Item": React.component<itemProps>
let \"ItemText": React.component<itemTextProps>
let \"ItemIcon": React.component<itemIconProps>

module RootView: {
  type props = rootProps
  let make: React.component<props>
}

module ItemView: {
  type props = itemProps
  let make: React.component<props>
}

module ItemTextView: {
  type props = itemTextProps
  let make: React.component<props>
}

module ItemIconView: {
  type props = itemIconProps
  let make: React.component<props>
}
