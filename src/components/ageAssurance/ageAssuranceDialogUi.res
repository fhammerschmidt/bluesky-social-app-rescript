module Style = NativeStyle

module Outer = {
  type props = {control: BadgeUi.dialogControl, onClose?: unit => unit, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module Button = {
  type props<'result> = {
    label: string,
    size: [#small | #large],
    color: [#primary | #secondary],
    variant: [#solid],
    disabled?: bool,
    onPress: unit => 'result,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'result>> = "Button"
}

module Admonition = {
  type props = {
    @as("type") kind: [#warning | #error | #tip],
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module EmailInput = {
  type props = {
    label: string,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    returnKeyType: [#done],
    autoCapitalize: [#none],
    autoComplete: [#off],
    autoCorrect: bool,
    onSubmitEditing: unit => promise<unit>,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

module AppealInput = {
  type props = {
    multiline: bool,
    isInvalid: bool,
    value: string,
    onChangeText: string => unit,
    label: string,
    numberOfLines: float,
    onSubmitEditing: unit => unit,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module LanguageSelect = {
  type props = {
    label: string,
    value?: string,
    onChange: string => unit,
    items: array<AgeAssuranceDialogConstants.language>,
    disabledBlueskySupportedLanguageSanitization: bool,
  }

  @module("#/components/LanguageSelect") external make: React.component<props> = "LanguageSelect"
}

module SimpleLinkSlot = {
  type props = {label: string, to: string, style?: Style.t}
  @module("#/components/Link") external make: React.component<props> = "SimpleInlineLinkText"
}

@module("#/lib/hooks/useTLDs") external useTlds: unit => option<Tldts.t> = "useTLDs"
type supportInput = {code: [#AA_DID], email?: string}

@module("#/lib/hooks/useCreateSupportLink")
external useCreateSupportLink: unit => supportInput => string = "useCreateSupportLink"

module ErrorView = {
  @@warning("-37")

  @unboxed
  type reason =
    | Xrpc(RescriptAtproto.AgeAssurance.xrpcResponseError)
    | Object(dict<unknown>)
    | String(string)
    | Number(float)
    | Boolean(bool)
    | BigInt(bigint)
    | Symbol(Symbol.t)
    | Function(unit => unknown)
    | @as(null) Null
    | @as(undefined) Undefined

  external fromRaw: JsPromise.reason => reason = "%identity"
}
