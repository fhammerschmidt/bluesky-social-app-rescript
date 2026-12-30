type buttonType = [
  | #primary
  | #secondary
  | #default
  | #inverted
  | #"primary-outline"
  | #"secondary-outline"
  | #"primary-light"
  | #"secondary-light"
  | #"default-light"
]

type props<'result> = {
  @as("type") kind?: buttonType,
  label?: string,
  style?: NativeStyle.t,
  labelContainerStyle?: NativeStyle.t,
  labelStyle?: NativeStyle.t,
  onPress?: NativeEvents.gestureResponderEvent => 'result,
  children?: React.element,
  testID?: string,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityLabelledBy?: string,
  onAccessibilityEscape?: unit => unit,
  withLoading?: bool,
  disabled?: bool,
}

let make: React.component<props<'result>>
let \"Button": React.component<props<'result>>
