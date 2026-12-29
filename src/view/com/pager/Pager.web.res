type handle = {setPage: int => unit}
type scrollState = [#idle | #dragging | #settling]

type tabBarInput = {
  selectedPage: int,
  onSelect?: int => unit,
  tabBarAnchor?: React.element,
  dragProgress: Reanimated.sharedValue<float>,
  dragState: Reanimated.sharedValue<scrollState>,
}

type props = {
  ref?: ReactRef.t<handle>,
  initialPage?: int,
  renderTabBar: tabBarInput => React.element,
  onTabPressed?: int => unit,
  onPageSelected?: int => unit,
  onPageScrollStateChanged?: scrollState => unit,
  testID?: string,
  children?: React.element,
}

@react.componentWithProps
let make = (
  {?ref, ?initialPage, renderTabBar, ?onTabPressed, ?onPageSelected, ?testID, ?children}: props,
) => {
  let (selectedPage, setSelectedPage) = ReactState.useIntState(initialPage->Option.getOr(0))
  let scrollYs = React.useRef([])
  let anchorRef = React.useRef(Nullable.null)
  let dragProgress = Reanimated.useSharedValue(Int.toFloat(selectedPage))
  let dragState = Reanimated.useSharedValue(#idle)
  let onTabBarSelect = React.useCallback4(index => {
    let scrollY = BrowserNavigation.scrollY
    let anchorTop = switch anchorRef.current {
    | Nullable.Value(anchor) => BrowserGeometry.verticalRect(anchor).top
    | _ => -scrollY
    }
    let isSticking = anchorTop <= 5.
    onTabPressed->Option.forEach(callback => callback(index))
    Array.setUnsafe(
      scrollYs.current,
      selectedPage,
      isSticking ? Nullable.make(BrowserNavigation.scrollY) : Nullable.null,
    )
    ReactState.flushSync(() => {
      setSelectedPage(index)
      onPageSelected->Option.forEach(callback => callback(index))
      ()
    })
    if isSticking {
      let restored = Array.getUnsafe(scrollYs.current, index)
      let top = restored->Nullable.toOption->Option.getOr(scrollY + anchorTop)
      BrowserNavigation.scrollWindowXY(0., top)
    }
  }, (selectedPage, setSelectedPage, onPageSelected, onTabPressed))
  ReactState.useImperativeHandleEveryRenderRef(
    ref->Option.getOr(ReactRef.Undefined),
    (): handle => {setPage: index => onTabBarSelect(index)},
  )
  <NativeView ?testID style={Styles.s->Dict.getUnsafe("hContentRegion")}>
    {renderTabBar({
      selectedPage,
      tabBarAnchor: <NativeView.WebRefView ref=anchorRef />,
      onSelect: index => onTabBarSelect(index),
      dragProgress,
      dragState,
    })}
    {React.Children.mapWithIndex(children->Option.getOr(React.null), (child, index) =>
      <NativeView
        key={"page-" ++ Int.toString(index)}
        style={selectedPage === index ? RescriptUi.flex1 : SearchShellUi.hidden}
      >
        {child}
      </NativeView>
    )}
  </NativeView>
}

let \"Pager" = make
