module Style = Bindings.NativeStyle

type filter = [#all | #curate | #mod | #"all-including-subscribed"]

type result = {
  data: Nullable.t<array<RescriptAtproto.Graph.listView>>,
  isFetching: bool,
  isFetched: bool,
  isError: bool,
  error: Nullable.t<unknown>,
  refetch: unit => promise<unknown>,
}

@module("#/state/queries/my-lists") external useMyListsQuery: filter => result = "useMyListsQuery"

@module("#/lib/styles") @scope("s") external contentContainer: Style.t = "contentContainer"

module ListCard = {
  type props = {view: RescriptAtproto.Graph.listView}
  @module("#/components/ListCard") external make: React.component<props> = "Default"
}

module List = {
  type props<'a, 'result> = {
    testID: option<string>,
    data: array<'a>,
    keyExtractor: 'a => string,
    renderItem: Bindings.NativeControls.FlatList.item<'a> => React.element,
    refreshing: bool,
    onRefresh: unit => 'result,
    contentContainerStyle: Style.t,
    removeClippedSubviews: bool,
    desktopFixedHeight: bool,
    sideBorders: bool,
  }

  @module("#/view/com/util/List") external make: React.component<props<'a, 'result>> = "List"
}

module NewListButton = {
  type props = {
    label: string,
    testID: string,
    color: [#secondary],
    variant?: [#solid],
    size: [#small],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
