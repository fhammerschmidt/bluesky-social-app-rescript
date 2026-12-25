module Style = Bindings.NativeStyle
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/lib/styles") @scope("s") external p10: Style.t = "p10"
type indexOptions = {index: int, animated: bool}
@send external scrollToIndex: (AddMembersFlowUi.listMethods, indexOptions) => unit = "scrollToIndex"
type renderItemProps = {item: FeedsListSlices.slice}

module List = {
  type props = {
    ref: React.ref<Nullable.t<AddMembersFlowUi.listMethods>>,
    data: array<FeedsListSlices.slice>,
    keyExtractor: FeedsListSlices.slice => string,
    contentContainerStyle: Style.t,
    renderItem: renderItemProps => React.element,
    refreshing: bool,
    onRefresh?: unit => promise<unit>,
    initialNumToRender: int,
    onEndReached: unit => unit,
    desktopFixedHeight: bool,
    keyboardShouldPersistTaps: [#handled],
    keyboardDismissMode: [#"on-drag"],
    sideBorders: bool,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

module EditLink = {
  type props = {
    testID: string,
    to: string,
    label: string,
    size: [#small],
    variant: [#ghost],
    color: [#secondary],
    shape: [#round],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module ErrorMessage = {
  type props = {message: string}

  @module("#/view/com/util/error/ErrorMessage")
  external make: React.component<props> = "ErrorMessage"
}
