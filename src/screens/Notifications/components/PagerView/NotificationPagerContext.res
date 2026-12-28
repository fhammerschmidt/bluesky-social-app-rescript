module Style = NativeStyle

type scrollState = [#idle | #dragging | #settling]

type renderProps = {
  selectedPage: int,
  selectPage: int => unit,
  dragProgress: Reanimated.sharedValue<float>,
  dragState: Reanimated.sharedValue<scrollState>,
}

type context = {
  ...renderProps,
  initialPage: int,
  onPageSelected: int => unit,
  onPageScrollStateChanged: scrollState => unit,
}

let pagerContext = React.createContext((None: option<context>))

module Provider = {
  let make = React.Context.provider(pagerContext)
}

let usePagerContext = () =>
  switch React.useContext(pagerContext) {
  | Some(context) => context
  | None => JsExn.throw(JsError.make("Pager components must be rendered within Pager.Root"))
  }

let usePager = () => {
  let {selectedPage, selectPage, dragProgress, dragState} = usePagerContext()
  {selectedPage, selectPage, dragProgress, dragState}
}

module RootView = {
  @react.component
  let make = (
    ~children,
    ~initialPage=0,
    ~onPageSelected=?,
    ~onTabPressed=?,
    ~onPageScrollStateChanged=?,
    ~style=?,
    ~testID=?,
  ) => {
    let (selectedPage, setSelectedPage) = ReactState.useIntState(initialPage)
    let selectedPageRef = React.useRef(initialPage)
    let dragProgress = Reanimated.useSharedValue(Int.toFloat(initialPage))
    let dragState = Reanimated.useSharedValue((#idle: scrollState))
    let handlePageSelected = React.useCallback1(page => {
      if page !== selectedPageRef.current {
        selectedPageRef.current = page
        setSelectedPage(page)
      }
      onPageSelected->Option.forEach(f => f(page))
    }, [onPageSelected])
    let selectPage = React.useCallback1(page => {
      onTabPressed->Option.forEach(f => f(page))
      if page !== selectedPageRef.current {
        selectedPageRef.current = page
        setSelectedPage(page)
      }
    }, [onTabPressed])
    let handlePageScrollStateChanged = React.useCallback1(
      state => onPageScrollStateChanged->Option.forEach(f => f(state)),
      [onPageScrollStateChanged],
    )
    let value = React.useMemo7((): option<context> => Some({
      initialPage,
      selectedPage,
      selectPage,
      dragProgress,
      dragState,
      onPageSelected: handlePageSelected,
      onPageScrollStateChanged: handlePageScrollStateChanged,
    }), (
      initialPage,
      selectedPage,
      selectPage,
      dragProgress,
      dragState,
      handlePageSelected,
      handlePageScrollStateChanged,
    ))
    <Provider value>
      <NativeView
        testID=?testID style={Style.Array([RescriptUi.flex1, style->Option.getOr(Style.Undefined)])}
      >
        {children}
      </NativeView>
    </Provider>
  }
}

module TabBarView = {
  @react.component
  let make = (~children) => children(usePager())
}
