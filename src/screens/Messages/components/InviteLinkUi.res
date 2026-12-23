module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Ui = RescriptUi
module JsValue = Bindings.JsValue

type link = {
  code: string,
  joinRule: string,
  requireApproval: bool,
  enabledStatus: string,
  createdAt: string,
}

type group = {joinLink: Nullable.t<link>, memberLimit: float}
@get external details: Util.convoWithDetails => group = "details"
type mutationOptions = {onSuccess?: unit => unit, onError: unit => unit}
type params = {joinRule: string, requireApproval: bool}
type ruleMutation = {mutate: params => unit, isPending: bool}
type mutation = {mutate: unit => unit, isPending: bool}

@module("#/state/queries/messages/create-join-link")
external useCreate: (string, mutationOptions) => ruleMutation = "useCreateJoinLink"

@module("#/state/queries/messages/edit-join-link")
external useEdit: (string, mutationOptions) => ruleMutation = "useEditJoinLink"

@module("#/state/queries/messages/disable-join-link")
external useDisable: (string, mutationOptions) => mutation = "useDisableJoinLink"

@module("#/state/queries/messages/enable-join-link")
external useEnable: (string, mutationOptions) => mutation = "useEnableJoinLink"

type composerParams = {text: string, logContext: string}
type composer = {openComposer: composerParams => unit}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

@module("#/lib/sharing") external shareUrl: string => promise<unknown> = "shareUrl"
type dateOptions = {dateStyle: string, timeStyle: string}

@module("#/lib/strings/time")
external formatDateTime: (Lingui.i18n, Date.t, dateOptions) => string = "formatDateTime"

@new external dateFromString: string => Date.t = "Date"
type otherOptions = {other: string}
@module("@lingui/core/macro") external pluralOtherText: (float, otherOptions) => string = "plural"
@module("#/env") external isWeb: bool = "IS_WEB"

@module("#/alf") @scope("atoms") external mbLg: Style.t = "mb_lg"
@module("#/alf") @scope("atoms") external mtLg: Style.t = "mt_lg"
@module("#/alf") @scope("atoms") external mtSm: Style.t = "mt_sm"
@module("#/alf") @scope("atoms") external mbSm: Style.t = "mb_sm"
@module("#/alf") @scope("atoms") external mt4xl: Style.t = "mt_4xl"
@module("#/alf") @scope("atoms") external gapLg: Style.t = "gap_lg"
@module("#/alf") @scope("atoms") external textLg: Style.t = "text_lg"
@module("#/alf") @scope("atoms") external pb2xl: Style.t = "pb_2xl"
@module("#/alf") @scope("atoms") external ptXl: Style.t = "pt_xl"
@module("#/alf") @scope("atoms") external pt0: Style.t = "pt_0"
@get external negative500: Ui.palette => string = "negative_500"
@get external lowContrast: Ui.themeAtoms => Ui.colorAtom = "text_contrast_low"

type buttonColor = [#primary | #secondary | #negative]

module Button = {
  type props = {
    label: string,
    color: buttonColor,
    size: [#large],
    disabled?: bool,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module StackedButton = {
  type props = {
    label: string,
    icon: TEMPLATE.icon,
    color: [#negative_subtle | #primary_subtle],
    style: Style.t,
    disabled?: bool,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "StackedButton"
}

module ToggleGroup = {
  type props = {
    label: string,
    @as("type") kind: [#radio],
    values: array<string>,
    onChange: array<string> => unit,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

module ToggleItem = {
  type renderState = {selected: bool}

  type props = {
    highlightRow: bool,
    label: string,
    name: string,
    style: Style.t,
    children: renderState => React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module RadioWithLabel = {
  type props = {label: string, selected: bool}
  @module("#/components/forms/Toggle") external make: React.component<props> = "RadioWithLabel"
}

module Outer = {
  type options = {preventExpansion: bool}

  type props = {
    control: BadgeUi.dialogControl,
    onClose: unit => unit,
    nativeOptions: options,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module Inner = {
  type props = {
    header: React.element,
    label: string,
    style: Style.t,
    contentContainerStyle: Style.t,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

type imageSource

@module("../../../../assets/images/chat-invite-friends.webp")
external infoImage: imageSource = "default"

module Image = {
  type props = {source: imageSource, style: Style.t, accessibilityIgnoresInvertColors: bool}
  @module("expo-image") external make: React.component<props> = "Image"
}

@module("react") external useState: 'a => ('a, 'a => unit) = "useState"
