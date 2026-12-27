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

module NumericCode = {
  type selection = {start: float, end: float}
  type selectionNativeEvent = {selection: selection}
  type selectionEvent = {nativeEvent: selectionNativeEvent}

  @module("react")
  external useSelectionState: selection => (selection, selection => unit) = "useState"

  type props = {
    onLayout: option<unit => Timer.timeoutId>,
    autoFocus: bool,
    accessible: bool,
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityRole: [#text],
    ref: ReactRef.callback<target>,
    value: string,
    onChangeText: string => unit,
    onSelectionChange: selectionEvent => unit,
    keyboardAppearance: [#light | #dark],
    inputMode: [#numeric],
    keyboardType: [#"number-pad"],
    textContentType: [#oneTimeCode],
    autoComplete: option<[#"sms-otp" | #"one-time-code"]>,
    onFocus: unit => unit,
    onBlur: unit => unit,
    maxLength: float,
    style: NativeStyle.t,
    caretHidden: bool,
    clearTextOnFocus: bool,
  }

  @module("react-native") external make: React.component<props> = "TextInput"
}

module SearchField = {
  type props = {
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
    accessibilityLabel: string,
    accessibilityHint: string,
  }

  @module("react-native") external make: React.component<props> = "TextInput"
}
