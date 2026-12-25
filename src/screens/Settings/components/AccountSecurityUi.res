module Style = Bindings.NativeStyle
module Client = RescriptAtproto.Client
@get @return(nullable) external accountEmail: BadgeUi.account => option<string> = "email"

type sessionApi = {
  logoutCurrentAccount: [#Settings] => unit,
  refreshSession: unit => promise<unknown>,
}

@module("#/state/session") external useSessionApi: unit => sessionApi = "useSessionApi"
type emailInput = {email: string}
type resetInput = {token: string, password: string}
type updateInput = {email: string, token: string, emailAuthFactor: bool}

@module("#/lexicons") @scope(("com", "atproto", "server"))
external requestPasswordReset: Client.method<emailInput, unit> = "requestPasswordReset"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external resetPassword: Client.method<resetInput, unit> = "resetPassword"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external requestEmailUpdate: Client.method<unit, unknown> = "requestEmailUpdate"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external updateEmail: Client.method<updateInput, unit> = "updateEmail"

@module("#/lib/xrpc-error")
external matchError: (
  Bindings.JsPromise.reason,
  Client.method<'params, 'result>,
) => option<string> = "matchXrpcError"

@module("#/lib/strings/errors")
external isNetworkError: Bindings.JsPromise.reason => bool = "isNetworkError"

let cleanError = reason => SettingsUtilityUi.cleanError(Bindings.JsValue.toUnknown(reason))
type logError = {safeMessage: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logError) => unit = "error"
type successToast = {@as("type") kind: [#success]}
@module("#/components/Toast") external showSuccess: (string, successToast) => unit = "show"
@module("#/env") external isNative: bool = "IS_NATIVE"

module Outer = {
  type props = {control: BadgeUi.dialogControl, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module OuterWithOptions = {
  type props = {
    control: BadgeUi.dialogControl,
    preventDismiss: bool,
    nativeOptions: Style.t,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module ScrollableInner = {
  type props = {
    accessibilityDescribedBy: string,
    accessibilityLabelledBy: string,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Paragraph = {
  type props = {nativeID: string, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "P"
}

module ErrorMessage = {
  type props = {message: string}

  @module("#/view/com/util/error/ErrorMessage")
  external make: React.component<props> = "ErrorMessage"
}

module Button = {
  type props<'result> = {
    testID?: string,
    variant?: [#solid | #ghost],
    color: [#primary | #primary_subtle | #secondary],
    size: [#small | #large],
    onPress: unit => 'result,
    label: string,
    disabled: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'result>> = "Button"
}

module TokenField = {
  type props<'result> = {
    testID?: string,
    autoFocus?: bool,
    value: string,
    onChangeText: string => unit,
    onSubmitEditing?: unit => 'result,
    editable?: bool,
  }

  @module("#/components/dialogs/EmailDialog/components/TokenField")
  external make: React.component<props<'result>> = "TokenField"
}

module PasswordField = {
  type props = {
    label: string,
    placeholder?: string,
    inputRef?: Bindings.NativeTextInput.inputRef,
    testID?: string,
    returnKeyType?: [#done],
    clearButtonMode?: [#"while-editing"],
    onSubmitEditing?: unit => unit,
    value: string,
    onChangeText: string => unit,
    autoComplete: [#"new-password" | #off],
    passwordRules: string,
  }

  @module("#/components/forms/PasswordField")
  external make: React.component<props> = "PasswordField"
}
