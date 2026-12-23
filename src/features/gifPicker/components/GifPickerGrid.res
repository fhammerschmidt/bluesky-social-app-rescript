module Types = GifPickerTypes
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module V = Bindings.JsValue
module A = AddMembersFlowUi
type listRef = React.ref<Nullable.t<A.listMethods>>

type props = {
  items: array<Types.gif>,
  header: React.element,
  hasData: bool,
  isFetchingNextPage: bool,
  error: unknown,
  fetchNextPage: unit => promise<unknown>,
  onEndReached: unit => unit,
  onSelectGif: Types.gif => unit,
  ref?: listRef,
}

type dimensions = {height: float}
@module("react-native") external useWindowDimensions: unit => dimensions = "useWindowDimensions"
@module("react-native") @scope("Platform") external platform: string = "OS"
@module("#/lib/strings/errors") external cleanError: unknown => string = "cleanError"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope("atoms") external pb0: Style.t = "pb_0"

module InnerFlatList = {
  type item = array<array<Types.gif>>
  type itemProps = {item: item}

  type props = {
    ref: Nullable.t<listRef>,
    data: array<item>,
    renderItem: itemProps => React.element,
    keyExtractor: (item, int) => string,
    contentContainerStyle: Style.t,
    webInnerStyle: Style.t,
    webInnerContentContainerStyle: Style.t,
    @as("ListHeaderComponent") listHeaderComponent: React.element,
    stickyHeaderIndices: array<int>,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    keyboardDismissMode: [#none | #"on-drag"],
    @as("ListFooterComponent") listFooterComponent: option<React.element>,
  }

  @module("#/components/Dialog") external make: React.component<props> = "InnerFlatList"
}

let impl = (
  {
    items,
    header,
    hasData,
    isFetchingNextPage,
    error,
    fetchNextPage,
    onEndReached,
    onSelectGif,
  }: props,
  ref,
) => {
  let {gtMobile} = Lists.useBreakpoints()
  let {height} = useWindowDimensions()
  let numColumns = gtMobile ? 3 : 2
  let columns = Types.distributeIntoColumns(items, numColumns)
  let data = hasData ? [columns] : []
  <InnerFlatList
    ref
    key={Int.toString(numColumns)}
    data
    renderItem={({item}) =>
      <View style={Style.Array([Ui.flexRow, Ui.gapSm])}>
        {React.array(
          item->Array.mapWithIndex((column, i) =>
            <View
              key={Int.toString(i)}
              style={Style.Array([
                Ui.flex1,
                Ui.gapSm,
                Style.Object(dict{"minWidth": V.toUnknown(0.)}),
              ])}
            >
              {React.array(
                column->Array.map(gif =>
                  React.jsxKeyed(
                    GifPickerItem.\"GifPickerItem",
                    {gif, onSelectGif},
                    ~key=gif.id,
                    (),
                  )
                ),
              )}
            </View>
          ),
        )}
      </View>}
    keyExtractor={(_, index) => `masonry-${Int.toString(index)}`}
    contentContainerStyle={Style.Array([
      Ui.native(Style.Array([pxXl, Style.Object(dict{"minHeight": V.toUnknown(height)})])),
    ])}
    webInnerStyle={Style.Array([Ui.web(Style.Object(dict{"minHeight": V.toUnknown("80vh")}))])}
    webInnerContentContainerStyle={Style.Array([Ui.web(pb0)])}
    listHeaderComponent={<>{header}</>}
    stickyHeaderIndices={[0]}
    onEndReached
    onEndReachedThreshold=1.
    keyboardDismissMode={platform == "web" ? #none : #"on-drag"}
    listFooterComponent={hasData
      ? Some(
          React.jsx(
            Lists.\"ListFooter",
            {
              isFetchingNextPage,
              error: Nullable.make(cleanError(error)),
              onRetry: fetchNextPage,
              style: Style.Object(dict{"borderTopWidth": V.toUnknown(0.)}),
            },
          ),
        )
      : None}
  />
}

let \"GifPickerGrid" = React.forwardRef(impl)
