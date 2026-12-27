module Root = {
  type props = TextField.rootProps
  let make = TextField.\"Root"
}

module Icon = {
  type props = TextField.iconProps
  let make = TextField.\"Icon"
}

let rawInput = TextField.\"Input"

module DialogInput = {
  type props = {
    testID: string,
    label: string,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    autoFocus?: bool,
    autoCapitalize: [#none | #words],
    autoCorrect?: bool,
    autoComplete?: [#url],
    keyboardType?: [#url],
    returnKeyType: [#done],
    onSubmitEditing: unit => unit,
    maxLength?: int,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module SuffixText = {
  type props = TextField.suffixProps
  let make = TextField.\"SuffixText"
}

module LabelText = {
  type props = TextField.labelProps
  let make = TextField.\"LabelText"
}

module ControlledInput = {
  type props = {
    label: string,
    value: option<string>,
    onChangeText: string => unit,
    multiline?: bool,
    style?: NativeStyle.t,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

module PhoneNumberInput = {
  type props = {
    label: string,
    value: string,
    onChangeText: string => unit,
    placeholder: Null.t<string>,
    keyboardType: option<[#"number-pad" | #"phone-pad"]>,
    autoComplete: [#tel],
    returnKeyType: option<[#next]>,
    onSubmitEditing: unit => unit,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

let useSharedInputStyles = TextField.useSharedInputStyles

module TokenInput = {
  type props<'result> = {
    testID?: string,
    accessibilityHint?: string,
    autoCapitalize: [#characters],
    autoComplete: [#off | #"one-time-code" | #"sms-otp"],
    autoCorrect: bool,
    spellCheck: bool,
    keyboardType: [#"visible-password" | #"ascii-capable"],
    autoFocus?: bool,
    blurOnSubmit?: bool,
    editable?: bool,
    isInvalid: bool,
    label: string,
    returnKeyType?: [#done | #next | #go | #search | #send | #default],
    value?: string,
    onChangeText: string => unit,
    onFocus?: NativeEvents.focusEvent => unit,
    onSubmitEditing?: unit => 'result,
  }

  @module("#/components/forms/TextField") external make: React.component<props<'result>> = "Input"
}
