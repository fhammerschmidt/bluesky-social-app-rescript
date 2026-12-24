type inputChange = {target: {"value": string}}
type focusEvent

type dateInputProps = {
  @as("type") kind: [#"datetime-local"],
  @as("aria-label") ariaLabel: option<string>,
  testID: option<string>,
  value: option<string>,
  onChange: option<inputChange => unit>,
  onFocus: option<focusEvent => unit>,
  onBlur: option<focusEvent => unit>,
  min: option<string>,
  max: option<string>,
  style: NativeStyle.t,
}

@module("react-native-web")
external createDateInput: (@as("input") _, dateInputProps) => React.element =
  "unstable_createElement"
