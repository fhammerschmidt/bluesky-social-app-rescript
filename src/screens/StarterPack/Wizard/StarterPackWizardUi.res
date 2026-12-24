type profileQueryOptions = {did: option<string>, staleTime?: float}

type profileQuery = {
  data: Nullable.t<Bindings.ProfileModeration.view>,
  isLoading: bool,
  isError: bool,
}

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

@module("#/env") external isWeb: bool = "IS_WEB"

module CloseButton = {
  type props = {
    label: string,
    variant: [#ghost],
    color: [#primary],
    size: [#small],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module EditList = {
  type props<'a> = {
    ref: ProfileSectionUi.listRef,
    data: array<'a>,
    renderItem: Bindings.NativeControls.FlatList.item<'a> => React.element,
    keyExtractor: ('a, int) => string,
    @as("ListHeaderComponent") listHeaderComponent: React.element,
    stickyHeaderIndices: array<int>,
    style: Style.t,
    webInnerStyle: Style.t,
    keyboardDismissMode: [#"on-drag"],
    removeClippedSubviews: bool,
    initialNumToRender: int,
  }

  @module("#/components/Dialog") external make: React.component<props<'a>> = "InnerFlatList"
}

module PlainText = {
  type props = {children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

module FooterAvatar = {
  type props = {@as("type") kind: [#user | #algo], size: float, avatar: Nullable.t<string>}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module FooterButton = {
  type props = {
    label: string,
    style: Style.t,
    color: [#primary],
    variant?: [#solid],
    size: [#large],
    onPress: unit => unit,
    disabled?: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module LoaderIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module EditButton = {
  type props = {
    label: string,
    color: [#secondary],
    size: [#small],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

type logDetails = {safeMessage: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logDetails) => unit = "error"
type errorToastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external showError: (string, errorToastOptions) => unit = "show"
