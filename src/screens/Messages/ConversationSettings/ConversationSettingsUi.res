module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
@module("#/alf") @scope("atoms") external roundedXs: Style.t = "rounded_xs"
@module("#/alf") @scope("atoms") external pointer: Style.t = "pointer"
@module("#/alf") @scope("atoms") external textRight: Style.t = "text_right"
@module("#/alf") @scope("atoms") external textLg: Style.t = "text_lg"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope("atoms") external mxSm: Style.t = "mx_sm"
@module("#/alf") @scope("atoms") external ptXl: Style.t = "pt_xl"
@module("#/alf") @scope("atoms") external mySm: Style.t = "my_sm"
@module("#/alf") @scope("atoms") external pLg: Style.t = "p_lg"
@module("react-native") external pressable: React.component<dict<unknown>> = "Pressable"

module PointerView = {
  type props = {
    onPointerEnter: unit => unit,
    onPointerLeave: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module SubtleHover = {
  type props = {hover: bool}
  @module("#/components/SubtleHover") external make: React.component<props> = "SubtleHover"
}

type navigationParams = {conversation: string}

@send
external navigateRequests: (
  DmInfoPanelUi.navigation,
  [#MessagesJoinRequests],
  navigationParams,
) => unit = "navigate"

type group = {memberCount: float, memberLimit: float}
@get external details: Util.convoWithDetails => group = "details"
@module("#/components/Link") external inlineLink: React.component<dict<unknown>> = "InlineLinkText"
type addResult = {addedMembers: Nullable.t<array<Profile.view>>}
type addOptions = {onSuccess: addResult => unit, onError: unknown => unit}
type addMutation = {mutate: DmInfoPanelUi.addParams => unit, isPending: bool}

@module("#/state/queries/messages/add-group-members")
external useAdd: (string, addOptions) => addMutation = "useAddGroupMembers"

type interacting = {interacting: bool}

module AddButton = {
  type props = {
    disabled: bool,
    label: string,
    onPress: unit => unit,
    children: interacting => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Loader = {
  type props = {size: [#md]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

@module("#/lib/constants") external maxGroupNameLength: float = "MAX_GROUP_NAME_GRAPHEME_LENGTH"
type graphemeCount = {text: string, maxCount: float}

@module("#/lib/strings/helpers")
external isOverMaxGraphemeCount: graphemeCount => bool = "isOverMaxGraphemeCount"

module PromptOuter = {
  type props = {control: BadgeUi.dialogControl, children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "Outer"
}

module PromptContent = {
  type props = {children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "Content"
}

module PromptTitleText = {
  @module("#/components/Prompt") external make: React.component<PromptContent.props> = "TitleText"
}

module PromptActions = {
  @module("#/components/Prompt") external make: React.component<PromptContent.props> = "Actions"
}

module PromptAction = {
  type props = {cta: string, onPress: unit => unit, disabled: bool}
  @module("#/components/Prompt") external make: React.component<props> = "Action"
}

module PromptCancel = {
  @module("#/components/Prompt") external make: React.component<dict<unknown>> = "Cancel"
}

module PromptBasic = {
  type props = {
    control: BadgeUi.dialogControl,
    title: string,
    description: string,
    confirmButtonCta: string,
    confirmButtonColor?: [#negative],
    cancelButtonCta: string,
    onConfirm: unit => unit,
  }

  @module("#/components/Prompt") external make: React.component<props> = "Basic"
}

module TextFieldRoot = {
  type props = {isInvalid: bool, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module TextFieldInput = {
  type props = {
    label: string,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    returnKeyType: [#done],
    autoCapitalize: [#none],
    autoComplete: [#off],
    autoCorrect: bool,
    autoFocus: bool,
    onSubmitEditing: option<unit => unit>,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}
