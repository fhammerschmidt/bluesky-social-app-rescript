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

type dateChange = {target: {"value": string, "valueAsDate": Nullable.t<Date.t>}}

type dateOnlyInputProps<'target> = {
  ref: ReactRef.t<'target>,
  @as("type") kind: [#date],
  @as("aria-label") ariaLabel: option<string>,
  @as("aria-description") ariaDescription: option<string>,
  testID: option<string>,
  value: option<string>,
  onChange: option<dateChange => unit>,
  onFocus: option<focusEvent => unit>,
  onBlur: option<focusEvent => unit>,
  placeholder: option<string>,
  min: option<string>,
  max: option<string>,
  style: NativeStyle.t,
}

@module("react-native-web")
external createDateOnlyInput: (@as("input") _, dateOnlyInputProps<'target>) => React.element =
  "unstable_createElement"

@send external preventFocusDefault: focusEvent => unit = "preventDefault"
