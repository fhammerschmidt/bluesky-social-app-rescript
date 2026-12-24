module Style = Bindings.NativeStyle

type page = {list: RescriptAtproto.Graph.listView, items: array<RescriptAtproto.Graph.listItemView>}
type data = {pages: array<page>}

type query = {
  data: Nullable.t<data>,
  isFetching: bool,
  isFetched: bool,
  isError: bool,
  error: Nullable.t<unknown>,
  refetch: unit => promise<unknown>,
  fetchNextPage: unit => promise<unknown>,
  hasNextPage: bool,
  isFetchingNextPage: bool,
}

@module("#/state/queries/list-members")
external useListMembersQuery: string => query = "useListMembersQuery"

module EditMembership = {
  type props = {control: BadgeUi.dialogControl, profile: option<Bindings.ProfileModeration.view>}

  @module("#/components/dialogs/lists/UserAddRemoveListsDialog")
  external make: React.component<props> = "UserAddRemoveListsDialog"
}

module ErrorMessage = {
  type props = {message: string, onPressTryAgain: option<unit => unit>}

  @module("#/view/com/util/error/ErrorMessage")
  external make: React.component<props> = "ErrorMessage"
}

module LoadMoreRetryBtn = {
  type props = {label: string, onPress: unit => unit}

  @module("#/view/com/util/LoadMoreRetryBtn")
  external make: React.component<props> = "LoadMoreRetryBtn"
}

module EditButton = {
  type props = {
    testID: string,
    label: string,
    onPress: RescriptUi.gestureEvent => unit,
    size: [#small],
    color: [#secondary],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@unboxed type fixedHeight = Number(float) | Enabled(bool)
type itemProp<'a> = {item: 'a}
type containerStyle = {minHeight: float}

module List = {
  type props<'a> = {
    testID: option<string>,
    ref: option<ProfileSectionUi.listRef>,
    data: array<'a>,
    keyExtractor: 'a => string,
    renderItem: itemProp<'a> => React.element,
    @as("ListHeaderComponent") listHeaderComponent: option<unit => React.element>,
    @as("ListFooterComponent") listFooterComponent: unit => React.element,
    refreshing: bool,
    onRefresh: unit => unit,
    headerOffset: float,
    contentContainerStyle: containerStyle,
    onScrolledDownChange: bool => unit,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    removeClippedSubviews: bool,
    desktopFixedHeight: fixedHeight,
  }

  @module("#/view/com/util/List") external make: React.component<props<'a>> = "List"
}
