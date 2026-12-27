module Root = {
  type props = {isInvalid?: bool, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module Icon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/forms/TextField") external make: React.component<props> = "Icon"
}

@module("#/components/forms/TextField")
external rawInput: React.component<dict<unknown>> = "Input"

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
  type props = {label: string, style?: NativeStyle.t, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "SuffixText"
}

module LabelText = {
  type props = {children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "LabelText"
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

type sharedInputStyles = {
  chromeHover: NativeStyle.t,
  chromeFocus: NativeStyle.t,
  chromeError: NativeStyle.t,
  chromeErrorHover: NativeStyle.t,
}

@module("#/components/forms/TextField")
external useSharedInputStyles: unit => sharedInputStyles = "useSharedInputStyles"
