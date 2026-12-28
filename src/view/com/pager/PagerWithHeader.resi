type scrollRef = React.ref<Nullable.t<ViewsTypes.listMethods>>
type childParams = {headerHeight: float, isFocused: bool, scrollElRef: scrollRef}
type childRenderer = childParams => React.element
@unboxed type children = Single(childRenderer) | Multiple(array<Null.t<childRenderer>>)
type headerInput = {setMinimumHeight: float => unit}

type props = {
  ref?: ReactRef.t<Pager.handle>,
  testID?: string,
  children: children,
  items: array<string>,
  isHeaderReady: bool,
  renderHeader?: headerInput => React.element,
  initialPage?: int,
  onPageSelected?: int => unit,
  onCurrentPageSelected?: int => unit,
  allowHeaderOverScroll?: bool,
  headerOverflowInset?: float,
}

let make: React.component<props>
let \"PagerWithHeader": React.component<props>
