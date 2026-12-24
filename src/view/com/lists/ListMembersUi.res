module Style = Bindings.NativeStyle

module ErrorMessage = {
  type props<'result> = {message: string, onPressTryAgain: option<unit => 'result>}

  @module("#/view/com/util/error/ErrorMessage")
  external make: React.component<props<'result>> = "ErrorMessage"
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
