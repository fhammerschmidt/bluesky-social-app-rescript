module Style = Bindings.NativeStyle

type metaTitle = {title?: string}
type metaView = {@as("external") external_: Nullable.t<metaTitle>}
type linkMeta = {error?: string, title?: string, view: Nullable.t<metaView>}
type uploadedIcon = {icon: RescriptAtproto.BlobRef.t, previewUrl: string}

@module("#/lib/link-meta/link-meta")
external getLinkMeta: (string, float) => promise<linkMeta> = "getLinkMeta"

@module("#/features/profileLinks/state")
external useUploadLinkIcon: unit => string => promise<Nullable.t<uploadedIcon>> =
  "useUploadLinkIcon"

@module("#/env") external isLiquidGlass: bool = "IS_LIQUID_GLASS"
@module("#/alf") @scope(("tokens", "space")) external spaceXl: float = "xl"
@module("#/alf") @scope(("tokens", "space")) external space2xl: float = "_2xl"
@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

@module("#/components/Link")
external createStaticClick: (unit => unit) => dict<unknown> = "createStaticClick"

@module("#/components/Link") external inlineLink: React.component<dict<unknown>> = "InlineLinkText"

@obj
external savedLink: (
  ~url: string,
  ~title: string=?,
  ~icon: RescriptAtproto.BlobRef.t=?,
  ~iconUrl: string=?,
  ~uri: string=?,
  unit,
) => ProfileLinkTypes.profileLink = ""

module Outer = {
  type webOptions = {alignCenter: bool}

  type props = {
    control: BadgeUi.dialogControl,
    webOptions: webOptions,
    nativeOptions: BadgeUi.DialogOuter.nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module FieldRoot = {
  type props = {isInvalid?: bool, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module Input = {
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
  type props = {label: string, style: Style.t, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "SuffixText"
}

module CancelButton = {
  type props = {
    label: string,
    size: [#small],
    shape: [#round],
    color: [#secondary],
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module SaveButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    disabled: bool,
    size: [#large],
    color: [#primary],
    style: Style.t,
    hoverStyle: option<dict<string>>,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RemoveButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    size: [#large],
    color: [#negative_subtle],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
