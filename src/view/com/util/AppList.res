type row = ViewsTypes.row
type handle = ViewsTypes.flatHandle
type insets = {top?: float, right?: float, bottom?: float, left?: float}
type token = {item: row, index: option<int>, isViewable: bool}
type viewabilityInfo = {viewableItems: array<token>, changed: array<token>}
type viewabilityConfig = {itemVisiblePercentThreshold: int, minimumViewTime?: float}
type itemSeen<'a> = ('a, option<int>) => unit

type separators = {
  highlight: unit => unit,
  unhighlight: unit => unit,
  updateProps: ([#leading | #trailing], dict<unknown>) => unit,
}

type renderInfo<'a> = {item: 'a, index: int, separators: Null.t<separators>}
type renderItem<'a> = renderInfo<'a> => React.element
type reachedStart = {distanceFromStart: float}
type reachedEnd = {distanceFromEnd: float}

// React accepts both an element and a component type (including memo objects).
// They overlap in JavaScript representation; expose only checked injections.
module Accessory: {
  type t
  type emptyProps = {}
  external element: React.element => t = "%identity"
  external component: React.component<emptyProps> => t = "%identity"
  let render: t => React.element
} = {
  type t
  type emptyProps = {}
  external element: React.element => t = "%identity"
  external component: React.component<emptyProps> => t = "%identity"
  external asElement: t => React.element = "%identity"
  external asComponent: t => React.component<emptyProps> = "%identity"

  let render = value =>
    if React.isValidElement(value) {
      asElement(value)
    } else {
      React.jsx(asComponent(value), {})
    }
}

type props<'a> = {
  onScrolledDownChange?: bool => unit,
  refreshing?: bool,
  onRefresh?: unit => unit,
  onItemSeen?: itemSeen<'a>,
  headerOffset?: float,
  sideBorders?: bool,
  disableTabletLayout?: bool,
  style?: NativeStyle.t,
  contentContainerStyle?: NativeStyle.t,
  progressViewOffset?: float,
  automaticallyAdjustsScrollIndicatorInsets?: bool,
  scrollIndicatorInsets?: insets,
  ref?: ReactRef.t<handle>,
  data?: Null.t<array<'a>>,
  children?: React.element,
  @as("ListHeaderComponent") listHeaderComponent?: Null.t<Accessory.t>,
  @as("ListFooterComponent") listFooterComponent?: Null.t<Accessory.t>,
  @as("ListEmptyComponent") listEmptyComponent?: Null.t<Accessory.t>,
  desktopFixedHeight?: ViewsTypes.desktopHeight,
  disableFullWindowScroll?: bool,
  keyExtractor?: ('a, int) => string,
  onStartReached?: reachedStart => unit,
  onStartReachedThreshold?: float,
  onEndReached?: reachedEnd => unit,
  onEndReachedThreshold?: float,
  onContentSizeChange?: (float, float) => unit,
  renderItem?: Null.t<renderItem<'a>>,
  extraData?: unknown,
  disableVirtualization?: bool,
  initialNumToRender?: int,
  testID?: string,
  scrollEnabled?: bool,
  showsVerticalScrollIndicator?: bool,
  keyboardShouldPersistTaps?: [#always | #never | #handled],
  keyboardDismissMode?: [#none | #"on-drag" | #interactive],
  stickyHeaderIndices?: array<int>,
  viewabilityConfig?: viewabilityConfig,
  bounces?: bool,
  removeClippedSubviews?: bool,
  windowSize?: float,
  maxToRenderPerBatch?: int,
  updateCellsBatchingPeriod?: float,
  contentInsetAdjustmentBehavior?: [#automatic | #never | #always | #scrollableAxes],
}

type defaults = {
  showsVerticalScrollIndicator: bool,
  onViewableItemsChanged: option<viewabilityInfo => unit>,
  viewabilityConfig: option<viewabilityConfig>,
}

type scrollsToTop = {scrollsToTop: bool}

type overrides = {
  automaticallyAdjustsScrollIndicatorInsets: option<bool>,
  scrollIndicatorInsets: option<insets>,
  indicatorStyle: [#white | #black],
  refreshControl: React.element,
  onScroll: Reanimated.scrollHandler,
  animatedProps: option<scrollsToTop>,
  scrollEventThrottle: int,
  style: NativeStyle.t,
  contentContainerStyle: NativeStyle.t,
  ref: ReactRef.t<handle>,
}

@module("#/lib/hooks/useNonReactiveCallback")
external useBoolCallback: (bool => unit) => bool => unit = "useNonReactiveCallback"

@module("#/lib/hooks/useNonReactiveCallback")
external useVoidCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

// Stdlib.List owns the unqualified module name. This parametric JSX interface
// points directly to the shared native/web memoized List value, not a wrapper.
@module("#/view/com/util/List") external make: React.component<props<'a>> = "List"
