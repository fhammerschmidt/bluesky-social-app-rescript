type profileQueryOptions = {did: option<string>, staleTime: float}
type profileQuery = {data: Nullable.t<Bindings.ProfileModeration.view>}

@module("#/state/queries/profile")
external useProfileQuery: profileQueryOptions => profileQuery = "useProfileQuery"

module Style = Bindings.NativeStyle

module ToggleItem = {
  type props = {
    name: string,
    label: string,
    value: bool,
    disabled: bool,
    onChange: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module CardAvatar = {
  type props = {
    @as("type") kind: [#user | #algo],
    size: float,
    avatar: Nullable.t<string>,
    moderation: Bindings.ProfileModeration.ui,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module SearchInput = {
  type props = {value: string, onChangeText: string => unit, onClearText: unit => unit}
  @module("#/components/forms/SearchInput") external make: React.component<props> = "SearchInput"
}

module Loader = {
  type props = {size: [#lg]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module SearchList = {
  type props<'a> = {
    data: option<array<'a>>,
    renderItem: Bindings.NativeControls.FlatList.item<'a> => React.element,
    keyExtractor: 'a => string,
    renderScrollComponent: dict<unknown> => React.element,
    keyboardShouldPersistTaps: [#handled],
    disableFullWindowScroll: bool,
    sideBorders: bool,
    style: Style.t,
    onEndReached: option<unit => unit>,
    onEndReachedThreshold: float,
    keyboardDismissMode: [#"on-drag"],
    @as("ListEmptyComponent") listEmptyComponent: React.element,
    @as("ListFooterComponent") listFooterComponent?: React.element,
  }

  @module("#/view/com/util/List") external make: React.component<props<'a>> = "List"
}

@module("#/env") external isNative: bool = "IS_NATIVE"
