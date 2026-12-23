type target
type inputRef = React.ref<Nullable.t<target>>

type props = {
  ref: inputRef,
  placeholder: string,
  value: string,
  onChangeText: string => unit,
  onFocus: unit => unit,
  onBlur: unit => unit,
  style: NativeStyle.t,
  placeholderTextColor: string,
  keyboardAppearance: [#light | #dark],
  returnKeyType: [#search],
  clearButtonMode: [#"while-editing"],
  maxLength: float,
  onKeyPress: NativeEvents.keyEvent => unit,
  autoCorrect: bool,
  autoComplete: [#off],
  autoCapitalize: [#none],
  autoFocus: bool,
  accessibilityLabel: string,
  accessibilityHint: string,
}

@module("react-native") external make: React.component<props> = "TextInput"

@send external focus: target => unit = "focus"

@send external blur: target => unit = "blur"
@module("react-native") external raw: React.component<dict<unknown>> = "TextInput"
type selection = {start: int, end: int}
type selectionNativeEvent = {selection: Nullable.t<selection>}
type selectionEvent = {nativeEvent: selectionNativeEvent}
