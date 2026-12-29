type row = ViewsTypes.row
type handle = ViewsTypes.flatHandle
type insets = {top?: float, right?: float, bottom?: float, left?: float}
type token = {item: row, index: option<int>, isViewable: bool}
type viewabilityInfo = {viewableItems: array<token>, changed: array<token>}
type viewabilityConfig = {itemVisiblePercentThreshold: int, minimumViewTime: float}
type itemSeen = (row, option<int>) => unit

type props = {
  onScrolledDownChange?: bool => unit,
  refreshing?: bool,
  onRefresh?: unit => unit,
  onItemSeen?: itemSeen,
  headerOffset?: float,
  sideBorders?: bool,
  disableTabletLayout?: bool,
  style?: NativeStyle.t,
  contentContainerStyle?: NativeStyle.t,
  progressViewOffset?: float,
  automaticallyAdjustsScrollIndicatorInsets?: bool,
  scrollIndicatorInsets?: insets,
  ref?: ReactRef.t<handle>,
  data?: array<row>,
  children?: React.element,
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
