module S = SearchablePeopleListState
module A = AddMembersFlowUi
module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module U = InitiateChatFlowUi

type convoQuery = {enabled: option<bool>, status: [#accepted], lockStatus: [#unlocked]}

@module("#/state/queries/messages/list-conversations")
external useConvos: convoQuery => U.convosResult = "useListConvosQuery"

@module("react") external useStringState: string => (string, string => unit) = "useState"

@module("react")
external useMemo11: (unit => 'a, ('b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l)) => 'a = "useMemo"

@module("react") external useMemo7: (unit => 'a, ('b, 'c, 'd, 'e, 'f, 'g, 'h)) => 'a = "useMemo"

module CloseButton = {
  type props = {
    label: string,
    size: [#small],
    shape: [#round],
    variant: [#ghost | #solid],
    color: [#secondary],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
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
    scrollIndicatorInsets: {"top": float},
    keyboardDismissMode: [#"on-drag"],
  }

  @module("#/components/Dialog") external make: React.component<props> = "InnerFlatList"
}

module Error = {
  type props = {message: string}
  @module("#/components/Error") external make: React.component<props> = "Error"
}

module LayoutView = {
  type props = {style: Style.t, onLayout: A.layoutEvent => unit, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}
