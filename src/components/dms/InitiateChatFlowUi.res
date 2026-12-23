module S = InitiateChatFlowState
module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module Ui = RescriptUi
module A = AddMembersFlowUi

type autocomplete = {
  data: Nullable.t<array<Profile.view>>,
  isError: bool,
  isFetching: bool,
  isPlaceholderData: bool,
}

@module("#/state/queries/actor-autocomplete")
external useAutocomplete: (string, bool, float) => autocomplete = "useActorAutocompleteQuery"

type followsResult = {data: Nullable.t<S.follows>}

@module("#/state/queries/profile-follows")
external useFollows: option<string> => followsResult = "useProfileFollowsQuery"

type convoQuery = {enabled: bool, status: [#accepted], lockStatus: [#unlocked]}
type convosResult = {data: Nullable.t<S.convos>, isError: bool}

@module("#/state/queries/messages/list-conversations")
external useConvos: convoQuery => convosResult = "useListConvosQuery"

type actorStatus = {canCreateGroups: Nullable.t<bool>, groupMemberLimit: Nullable.t<float>}
type statusResult = {data: Nullable.t<actorStatus>}

@module("#/state/queries/messages/get-status")
external useStatus: unit => statusResult = "useChatActorStatusQuery"

type flags = {groupChatDisabled: bool}
type ageAssurance = {flags: flags}
@module("#/ageAssurance") external useAgeAssurance: unit => ageAssurance = "useAgeAssurance"

@module("#/components/Dialog")
external useDialogControl: unit => BadgeUi.dialogControl = "useDialogControl"

@module("react")
external useMemo15: (
  unit => 'a,
  ('b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l, 'm, 'n, 'o, 'p),
) => 'a = "useMemo"

@module("react")
external useMemo21: (
  unit => 'a,
  ('b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l, 'm, 'n, 'o, 'p, 'q, 'r, 's, 't, 'u, 'v),
) => 'a = "useMemo"

@module("react") external useCallback7: ('a, ('b, 'c, 'd, 'e, 'f, 'g, 'h)) => 'a = "useCallback"
@module("#/alf") @scope("atoms") external pbXs: Style.t = "pb_xs"
@module("#/alf") @scope("atoms") external ptXl: Style.t = "pt_xl"
@module("#/alf") @scope("atoms") external maxWFull: Style.t = "max_w_full"
@module("#/alf") @scope("atoms") external plXs: Style.t = "pl_xs"
@get external bgContrast25: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_25"
@get external contrast50: Ui.palette => string = "contrast_50"

module RenderButton = {
  type props = {
    label: string,
    disabled?: bool,
    onPress: unit => unit,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ToggleGroup = {
  type props = {
    values: array<string>,
    onChange: array<string> => unit,
    @as("type") kind: [#checkbox],
    maxSelections: option<float>,
    label: string,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

module TextFieldInput = {
  type props = {
    label: string,
    value: string,
    returnKeyType: [#next],
    keyboardAppearance: [#light | #dark],
    selectTextOnFocus: bool,
    autoFocus: bool,
    accessibilityRole: [#text],
    clearButtonMode: [#"while-editing"],
    autoCorrect: bool,
    autoComplete: [#off],
    autoCapitalize: [#none],
    onChangeText: string => unit,
    onSubmitEditing: option<unit => unit>,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

module BasicPrompt = {
  type props = {
    control: BadgeUi.dialogControl,
    title: string,
    description: string,
    confirmButtonCta: string,
    onConfirm: unit => unit,
    showCancel: bool,
  }

  @module("#/components/Prompt") external make: React.component<props> = "Basic"
}

module InnerFlatList = {
  type itemProps = {item: S.item}

  type props = {
    ref: React.ref<Nullable.t<A.listMethods>>,
    data: array<S.item>,
    renderItem: itemProps => React.element,
    @as("ListHeaderComponent") listHeaderComponent: React.element,
    stickyHeaderIndices: array<int>,
    keyExtractor: S.item => string,
    style: Style.t,
    webInnerContentContainerStyle: Style.t,
    webInnerStyle: Style.t,
    scrollIndicatorInsets: A.scrollIndicatorInsets,
    keyboardDismissMode: [#"on-drag"],
    footer: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "InnerFlatList"
}

@module("#/alf") @scope("atoms") external pbSm: Style.t = "pb_sm"
