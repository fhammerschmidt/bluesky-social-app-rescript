module Style = NativeStyle

module Button = {
  type props = {
    label: string,
    accessibilityHint?: string,
    color: [#primary | #secondary],
    size: [#large],
    variant?: [#solid | #ghost],
    onPress?: unit => unit,
    disabled?: bool,
    testID?: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Admonition = {
  type props = {@as("type") kind: [#error], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module EmailInput = {
  type props = {
    testID: string,
    label: string,
    autoCapitalize: [#none],
    autoFocus: bool,
    autoCorrect: bool,
    autoComplete: [#email],
    value: string,
    onChangeText: string => unit,
    editable: bool,
    accessibilityHint: string,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

module NewPasswordInput = {
  type props = {
    testID: string,
    label: string,
    returnKeyType: [#done],
    autoComplete: [#"new-password"],
    passwordRules: string,
    clearButtonMode: [#"while-editing"],
    value: string,
    onChangeText: string => unit,
    onSubmitEditing: unit => unit,
    editable: bool,
    accessibilityHint: string,
  }

  @module("#/components/forms/PasswordField")
  external make: React.component<props> = "PasswordField"
}

@module("#/logger") @scope("logger")
external warn: (string, {"error": JsPromise.reason}) => unit = "warn"

@module("#/lib/strings/errors") external cleanError: JsPromise.reason => string = "cleanError"
