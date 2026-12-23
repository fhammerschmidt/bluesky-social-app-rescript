module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Profile = Bindings.ProfileModeration
module State = AddMembersFlowState
module Lingui = Bindings.Lingui

type autocomplete = {data: Nullable.t<array<Profile.view>>, isError: bool, isFetching: bool}

@module("#/state/queries/actor-autocomplete")
external useAutocomplete: (string, bool, float) => autocomplete = "useActorAutocompleteQuery"

type followsResult = {data: Nullable.t<State.follows>}

@module("#/state/queries/profile-follows")
external useFollows: option<string> => followsResult = "useProfileFollowsQuery"

type memberParams = {convoId: string, placeholderData: array<Profile.view>}
type membersResult = {data?: array<Profile.view>, isPending: bool}

@module("#/state/queries/messages/list-convo-members")
external useMembers: memberParams => membersResult = "useListConvoMembersQuery"

@module("#/components/Dialog")
external useDialogContext: unit => BadgeUi.dialogControl = "useDialogContext"

@module("react") external useNumberState: float => (float, float => unit) = "useState"

@module("react")
external useMemo9: (unit => 'a, ('b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j)) => 'a = "useMemo"

@module("react")
external useMemo15: (
  unit => 'a,
  ('b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l, 'm, 'n, 'o, 'p),
) => 'a = "useMemo"

@module("react") external useMemo3: (unit => 'a, ('b, 'c, 'd)) => 'a = "useMemo"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/alf") external android: Style.t => Style.t = "android"
@get external borderRadius: Style.t => float = "borderRadius"
@module("#/alf") @scope("atoms") external ptLg: Style.t = "pt_lg"
@module("#/alf") @scope("atoms") external pt4xl: Style.t = "pt_4xl"
@module("#/alf") @scope("atoms") external borderB: Style.t = "border_b"
@module("#/alf") @scope("atoms") external px5xl: Style.t = "px_5xl"
@module("#/alf") @scope("atoms") external ptXs: Style.t = "pt_xs"
@module("#/alf") @scope("atoms") external ptMd: Style.t = "pt_md"
@module("#/alf") @scope("atoms") external contents: Style.t = "contents"
@module("#/alf") @scope("atoms") external py0: Style.t = "py_0"
@module("#/alf") @scope("atoms") external px0: Style.t = "px_0"
type layoutEvent = {nativeEvent: {"layout": {"height": float}}}

module LayoutView = {
  type props = {onLayout: layoutEvent => unit, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module Button = {
  type props = {
    label: string,
    size: [#large | #small],
    shape?: [#round],
    variant?: [#ghost],
    color: [#primary | #secondary],
    style?: Style.t,
    disabled?: bool,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size: [#lg | #md]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module Loader = {
  type props = {size: [#lg | #xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module ToggleGroup = {
  type props = {
    values: array<string>,
    onChange: array<string> => unit,
    @as("type") kind: [#checkbox],
    maxSelections: float,
    label: string,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

type listMethods
type scrollToOffset = {offset: float, animated: bool}
@send external scrollToOffset: (listMethods, scrollToOffset) => unit = "scrollToOffset"
@send external focus: DmProfilePickerUi.inputTarget => unit = "focus"
@val external setImmediate: (unit => unit) => unknown = "setImmediate"
type scrollIndicatorInsets = {top: float, bottom: float}

module InnerFlatList = {
  type renderItemProps = {item: State.item}

  type props = {
    ref: React.ref<Nullable.t<listMethods>>,
    data: array<State.item>,
    renderItem: renderItemProps => React.element,
    @as("ListHeaderComponent") listHeaderComponent: React.element,
    stickyHeaderIndices: array<int>,
    @as("ListEmptyComponent") listEmptyComponent: option<React.element>,
    keyExtractor: State.item => string,
    style: Style.t,
    contentContainerStyle: option<Style.t>,
    webInnerContentContainerStyle: Style.t,
    webInnerStyle: Style.t,
    scrollIndicatorInsets: scrollIndicatorInsets,
    keyboardDismissMode: [#"on-drag"],
    footer: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "InnerFlatList"
}

module FlatListFooter = {
  @module("#/components/Dialog") external make: React.component<LayoutView.props> = "FlatListFooter"
}

@get external rawClose: BadgeUi.dialogControl => unit => unit = "close"
@val @scope("Math") external max: (float, float) => float = "max"
