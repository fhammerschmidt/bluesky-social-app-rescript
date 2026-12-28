type scrollRef = React.ref<Nullable.t<Reanimated.scrollView>>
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

module Style = NativeStyle
module Ui = RescriptUi

let visibleChildren = children =>
  switch children {
  | Single(render) => [render]
  | Multiple(children) => children->Array.filterMap(Null.toOption)
  }

let noop = _ => ()

module PagerItem = {
  @react.component
  let make = (~isFocused, ~renderTab: childRenderer) => {
    let scrollElRef = Reanimated.useAnimatedRef()
    renderTab({headerHeight: 0., isFocused, scrollElRef})
  }
}

module PagerHeader = {
  @react.component
  let make = (
    ~currentPage,
    ~items,
    ~isHeaderReady,
    ~testID=?,
    ~renderHeader: option<headerInput => React.element>=?,
    ~onCurrentPageSelected=?,
    ~onSelect=?,
    ~tabBarAnchor=?,
  ) => <>
    <Layout.CenterView>
      {renderHeader
      ->Option.map(render => render({setMinimumHeight: noop}))
      ->Option.getOr(React.null)}
    </Layout.CenterView>
    {tabBarAnchor->Option.getOr(React.null)}
    <Layout.CenterView
      style={Style.Array([
        Ui.z10,
        Ui.web(
          Style.Array([
            Ui.sticky,
            Style.Object(
              dict{
                "top": JsValue.toUnknown(0),
                "display": JsValue.toUnknown(isHeaderReady ? None : Some("none")),
              },
            ),
          ]),
        ),
      ])}
    >
      <PagerTabBarUi
        ?testID
        items
        selectedPage=currentPage
        ?onSelect
        onPressSelected=?onCurrentPageSelected
        dragProgress=?None
        dragState=?None
      />
    </Layout.CenterView>
  </>

  let make = React.memo(make)
}

let impl = (
  {
    children,
    ?testID,
    items,
    isHeaderReady,
    ?renderHeader,
    ?initialPage,
    ?onPageSelected,
    ?onCurrentPageSelected,
  }: props,
  ref: ReactRef.t<Pager.handle>,
) => {
  let (currentPage, setCurrentPage) = ReactState.useIntState(initialPage->Option.getOr(0))
  let renderTabBar = React.useCallback6(
    ({?onSelect, ?tabBarAnchor}: Pager.tabBarInput) =>
      <PagerHeader
        items
        ?renderHeader
        isHeaderReady
        currentPage
        ?onCurrentPageSelected
        ?onSelect
        ?tabBarAnchor
        ?testID
      />,
    (items, isHeaderReady, renderHeader, currentPage, onCurrentPageSelected, testID),
  )
  let onPageSelectedInner = React.useCallback2(index => {
    setCurrentPage(index)
    onPageSelected->Option.forEach(callback => callback(index))
    ()
  }, (onPageSelected, setCurrentPage))
  <Pager ref ?testID ?initialPage onPageSelected=onPageSelectedInner renderTabBar>
    {children
    ->visibleChildren
    ->Array.mapWithIndex((renderTab, index) =>
      <NativeView.Collapsable
        key={Int.toString(index)}
        collapsable=false
        style={Style.Object(
          dict{"display": JsValue.toUnknown(isHeaderReady ? None : Some("none"))},
        )}
      >
        <PagerItem isFocused={index === currentPage} renderTab />
      </NativeView.Collapsable>
    )
    ->React.array}
  </Pager>
}

let make = ReactState.forwardRefWithRefs(impl)
let \"PagerWithHeader" = make
