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

module Style = NativeStyle
module Ui = RescriptUi

let visibleChildren = children =>
  switch children {
  | Single(render) => [render]
  | Multiple(children) => children->Array.filterMap(Null.toOption)
  }

let roundedHeight = height => Math.round(height * 2.) / 2.
let noop = @directive("'worklet'") (_, _) => ()
let scrollTo: Reanimated.scrollToNodeFn<ViewsTypes.listMethods> = Reanimated.scrollToNodeValue

module PagerItem = {
  @react.component
  let make = (
    ~headerHeight,
    ~index,
    ~isFocused,
    ~isReady,
    ~registerRef,
    ~onScrollWorklet,
    ~renderTab: childRenderer,
  ) => {
    let scrollElRef = Reanimated.useAnimatedNodeRef()
    React.useEffect3(() => {
      registerRef(Nullable.make(scrollElRef), index)
      Some(() => registerRef(Nullable.null, index))
    }, (scrollElRef, registerRef, index))
    if !isReady {
      React.null
    } else {
      <ScrollContext onScroll=onScrollWorklet>
        {renderTab({headerHeight, isFocused, scrollElRef})}
      </ScrollContext>
    }
  }
}

module PagerHeader = {
  type props = {
    currentPage: int,
    headerOnlyHeight: float,
    isHeaderReady: bool,
    items: array<string>,
    scrollY: Reanimated.sharedValue<float>,
    testID?: string,
    renderHeader?: headerInput => React.element,
    onHeaderOnlyLayout: float => unit,
    onTabBarLayout: NativeEvents.sizeEvent => unit,
    onCurrentPageSelected?: int => unit,
    onSelect?: int => unit,
    allowHeaderOverScroll?: bool,
    headerOverflowInset?: float,
    dragProgress: Reanimated.sharedValue<float>,
    dragState: Reanimated.sharedValue<Pager.scrollState>,
  }

  let tabBarMobile = Style.Object(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "zIndex": JsValue.toUnknown(1),
      "top": JsValue.toUnknown(0),
      "left": JsValue.toUnknown(0),
      "width": JsValue.toUnknown("100%"),
    },
  )

  @react.componentWithProps
  let make = (
    {
      currentPage,
      headerOnlyHeight,
      isHeaderReady,
      items,
      scrollY,
      ?testID,
      ?renderHeader,
      onHeaderOnlyLayout,
      onTabBarLayout,
      ?onCurrentPageSelected,
      ?onSelect,
      ?allowHeaderOverScroll,
      ?headerOverflowInset,
      dragProgress,
      dragState,
    }: props,
  ) => {
    let theme = Ui.useTheme()
    let (minimumHeaderHeight, setMinimumHeaderHeight) = ReactState.useFloatState(0.)
    let allowHeaderOverScroll = allowHeaderOverScroll->Option.getOr(false)
    // Only notify the animated style while the derived header translation changes.
    let headerTranslateY = Reanimated.useDerivedValue(@directive("'worklet'") () => {
      let translateY =
        Math.min(
          scrollY->Reanimated.get,
          Math.max(headerOnlyHeight - minimumHeaderHeight, 0.),
        ) * -1.
      allowHeaderOverScroll ? translateY : Math.min(translateY, 0.)
    })
    let headerTransform = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{
        "transform": JsValue.toUnknown([
          {Reanimated.TranslateYLayout.translateY: headerTranslateY->Reanimated.getDerived},
        ]),
      },
    ))
    let headerRef = React.useRef(Null.null)
    let fallbackHeaderOnlyHeight = React.useRef(0.)
    let pointerEvents = AppEnv.isIos ? #auto : #"box-none"
    <Reanimated.View
      pointerEvents
      style={Style.Array([tabBarMobile, headerTransform, Style.Object(theme.atoms.bg)])}
    >
      <NativeView.HeaderMeasureView
        ref=headerRef
        pointerEvents
        collapsable=false
        onLayout={event => {
          if isHeaderReady {
            fallbackHeaderOnlyHeight.current = event.nativeEvent["layout"].height
          }
        }}
      >
        <Layout.CenterView
          pointerEvents=#"box-none"
          style={switch headerOverflowInset {
          | Some(inset) =>
            Style.Object(
              dict{
                "overflow": JsValue.toUnknown("hidden"),
                "marginVertical": JsValue.toUnknown(-inset),
                "paddingVertical": JsValue.toUnknown(inset),
              },
            )
          | None => Style.False
          }}
        >
          {renderHeader
          ->Option.map(render => render({setMinimumHeight: setMinimumHeaderHeight}))
          ->Option.getOr(React.null)}
        </Layout.CenterView>
        {isHeaderReady
          ? <NativeView.CollapsableLayoutMarker
              collapsable=false
              onLayout={_ =>
                switch headerRef.current {
                | Null.Value(header) =>
                  NativeView.measureOptionalHeight(header, (_, _, _, height) =>
                    onHeaderOnlyLayout(height->Option.getOr(fallbackHeaderOnlyHeight.current))
                  )
                | _ => ()
                }}
            />
          : ReactElements.falseNode}
      </NativeView.HeaderMeasureView>
      <NativeView.LayoutWithStyle
        onLayout=onTabBarLayout
        style={Style.Object(
          dict{
            "opacity": JsValue.toUnknown(isHeaderReady ? 1 : 0),
            "pointerEvents": JsValue.toUnknown(isHeaderReady ? "auto" : "none"),
          },
        )}
      >
        <TabBar
          ?testID
          items
          selectedPage=currentPage
          ?onSelect
          onPressSelected=?onCurrentPageSelected
          dragProgress
          dragState
        />
      </NativeView.LayoutWithStyle>
    </Reanimated.View>
  }

  let make = React.memo(make)
}

@react.componentWithProps
let make = (
  {
    ?ref,
    children,
    ?testID,
    items,
    isHeaderReady,
    ?renderHeader,
    ?initialPage,
    ?onPageSelected,
    ?onCurrentPageSelected,
    ?allowHeaderOverScroll,
    ?headerOverflowInset,
  }: props,
) => {
  let (currentPage, setCurrentPage) = ReactState.useIntState(initialPage->Option.getOr(0))
  let (tabBarHeight, setTabBarHeight) = ReactState.useFloatState(0.)
  let (headerOnlyHeight, setHeaderOnlyHeight) = ReactState.useFloatState(0.)
  let scrollY = Reanimated.useSharedValue(0.)
  let headerHeight = headerOnlyHeight + tabBarHeight
  let onTabBarLayout = React.useCallback0((event: NativeEvents.sizeEvent) => {
    let height = event.nativeEvent["layout"].height
    if height > 0. {
      setTabBarHeight(roundedHeight(height))
    }
  })
  let onHeaderOnlyLayout = React.useCallback0(height => {
    if height > 0. {
      setHeaderOnlyHeight(roundedHeight(height))
    }
  })
  let renderTabBar = ReactState.useCallback12(
    ({?onSelect, dragProgress, dragState}: Pager.tabBarInput) =>
      <PagerHeaderContext scrollY headerHeight=headerOnlyHeight>
        <PagerHeader
          headerOnlyHeight
          items
          isHeaderReady
          ?renderHeader
          currentPage
          ?headerOverflowInset
          ?onCurrentPageSelected
          onTabBarLayout
          onHeaderOnlyLayout
          ?onSelect
          scrollY
          ?testID
          ?allowHeaderOverScroll
          dragProgress
          dragState
        />
      </PagerHeaderContext>,
    (
      headerOnlyHeight,
      items,
      isHeaderReady,
      renderHeader,
      currentPage,
      onCurrentPageSelected,
      onTabBarLayout,
      onHeaderOnlyLayout,
      scrollY,
      testID,
      allowHeaderOverScroll,
      headerOverflowInset,
    ),
  )
  let scrollRefs = Reanimated.useSharedValue([])
  let registerRef = React.useCallback1((scrollRef, index) => {
    scrollRefs->Reanimated.modify(@directive("'worklet'") refs => {
      Array.setUnsafe(refs, index, scrollRef)
      refs
    })
  }, [scrollRefs])
  let lastForcedScrollY = Reanimated.useSharedValue(0.)
  let adjustScrollForOtherPages = React.useCallback5(@directive("'worklet'") state => {
    if state === #dragging {
      let forcedScrollY = Math.min(scrollY->Reanimated.get, headerOnlyHeight)
      if lastForcedScrollY->Reanimated.get !== forcedScrollY {
        lastForcedScrollY->Reanimated.set(forcedScrollY)
        let refs = scrollRefs->Reanimated.get
        for index in 0 to refs->Array.length - 1 {
          if index !== currentPage {
            switch Array.getUnsafe(refs, index) {
            | Nullable.Value(scrollRef) => scrollTo(scrollRef, 0., forcedScrollY, false)->ignore
            | _ => ()
            }
          }
        }
      }
    }
  }, (currentPage, headerOnlyHeight, lastForcedScrollY, scrollRefs, scrollY))
  let onScrollWorklet = React.useCallback2(
    @directive("'worklet'") (event: Reanimated.scrollEvent, _) => {
      let nextScrollY = event.contentOffset["y"]
      let isPossiblyInvalid =
        headerHeight > 0. && Math.round(nextScrollY * 2.) / 2. === -headerHeight
      if !isPossiblyInvalid {
        scrollY->Reanimated.set(nextScrollY)
      }
    },
    (scrollY, headerHeight),
  )
  let onPageSelectedInner = React.useCallback2(index => {
    setCurrentPage(index)
    onPageSelected->Option.forEach(callback => callback(index))
    ()
  }, (onPageSelected, setCurrentPage))
  let onTabPressed = React.useCallback1(
    _ => Reanimated.scheduleOnUI1(adjustScrollForOtherPages, #dragging),
    [adjustScrollForOtherPages],
  )
  <Pager
    ?ref
    ?testID
    ?initialPage
    onTabPressed
    onPageSelected=onPageSelectedInner
    renderTabBar
    onPageScrollStateChanged=adjustScrollForOtherPages
  >
    {children
    ->visibleChildren
    ->Array.mapWithIndex((renderTab, index) =>
      <NativeView.Collapsable key={Int.toString(index)} collapsable=false>
        <PagerItem
          headerHeight
          index
          isReady={isHeaderReady && headerOnlyHeight > 0. && tabBarHeight > 0.}
          isFocused={index === currentPage}
          onScrollWorklet={index === currentPage ? onScrollWorklet : noop}
          registerRef
          renderTab
        />
      </NativeView.Collapsable>
    )
    ->React.array}
  </Pager>
}

let \"PagerWithHeader" = make
