// Typed app boundary until the signup state and forms are fully migrated.
type links = {termsOfService?: string, privacyPolicy?: string}
type serviceDescription = {inviteCodeRequired?: bool, links?: links}
type errorField = [#"invite-code" | #email | #handle | #password | #"date-of-birth"]

type state = {
  activeStep: int,
  serviceUrl: string,
  serviceDescription?: serviceDescription,
  dateOfBirth: option<Date.t>,
  email: string,
  password: string,
  inviteCode: string,
  error: string,
  errorField?: errorField,
  isLoading: bool,
}

@tag("type")
type action =
  | @as("setError") SetError({value: string, field?: errorField})
  | @as("setServiceUrl") SetServiceUrl({value: string})
  | @as("setEmail") SetEmail({value: string})
  | @as("setPassword") SetPassword({value: string})
  | @as("setInviteCode") SetInviteCode({value: string})
  | @as("setDateOfBirth") SetDateOfBirth({value: Date.t})
  | @as("clearError") ClearError({})
  | @as("next") Next({})

type context = {state: state, dispatch: action => unit}
@module("#/screens/Signup/state") external useSignupContext: unit => context = "useSignupContext"

@module("#/components/PolicyUpdateOverlay/usePreemptivelyCompleteActivePolicyUpdate")
external usePreemptivelyCompleteActivePolicyUpdate: unit => unit => unit =
  "usePreemptivelyCompleteActivePolicyUpdate"

@module("#/logger") @scope("logger")
external logDateError: (string, {"hasDate": bool}) => unit = "error"

@module("#/alf") external native: 'a => option<'a> = "native"

module HostingProvider = {
  type props = {minimal: bool, serviceUrl: string, onSelectServiceUrl: string => unit}

  @module("#/components/forms/HostingProvider")
  external make: React.component<props> = "HostingProvider"
}

module TextInput = {
  type props = {
    testID?: string,
    inputRef?: NativeTextInput.inputRef,
    onChangeText: string => unit,
    label: string,
    value: string,
    autoCapitalize: [#none],
    autoComplete: [#email],
    keyboardType: [#"email-address"],
    returnKeyType: [#next],
    submitBehavior: option<[#submit]>,
    onSubmitEditing: option<unit => unit>,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

module PasswordField = {
  type props = {
    isInvalid: bool,
    testID: string,
    inputRef: NativeTextInput.inputRef,
    onChangeText: string => unit,
    label: string,
    value: string,
    autoComplete: [#"new-password"],
    returnKeyType: [#next],
    submitBehavior: option<[#blurAndSubmit]>,
    onSubmitEditing: option<unit => unit>,
    passwordRules: string,
  }

  @module("#/components/forms/PasswordField")
  external make: React.component<props> = "PasswordField"
}

module DateField = {
  type target
  @send external focus: target => unit = "focus"
  @unboxed type value = Text(string) | Date(Date.t)

  type props = {
    testID: string,
    inputRef: React.ref<Nullable.t<target>>,
    value: value,
    isInvalid: bool,
    onChangeDate: string => unit,
    label: string,
    placeholder: string,
    accessibilityHint: string,
    maximumDate: Date.t,
  }

  @module("#/components/forms/DateField") external make: React.component<props> = "DateField"

  module LabelText = {
    type props = {children: React.element}
    @module("#/components/forms/DateField") external make: React.component<props> = "LabelText"
  }
}

module Loader = {
  type props = {size: [#xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module Admonition = {
  type props = {@as("type") kind: [#info | #warning | #error], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"

  module Outer = {
    type props = {@as("type") kind: [#error], children: React.element}
    @module("#/components/Admonition") external make: React.component<props> = "Outer"
  }
}

module LinkSlot = {
  type props = {label: string, to: string, children?: React.element}
  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}
