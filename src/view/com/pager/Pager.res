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

module AnimatedPager = {
  let make = NativePager.animatedSource->Reanimated.createAnimatedComponent->React.memo
}

module DrawerGestureRequireFail = {
  @react.component
  let make = (~children) => {
    let drawerGesture = React.useContext(DrawerLayout.gestureContext)
    let nativeGesture = GestureHandler.useNativeGestureWithFailure({requireToFail: drawerGesture})
    <GestureHandler.NativeDetector gesture=nativeGesture>{children}</GestureHandler.NativeDetector>
  }
}

// Reanimated subscribes to the same three native event shapes and computes
// dependency changes from the actual registered handlers.
let usePagerHandlers = (handlers: NativePager.eventHandlers) => {
  let {doDependenciesDiffer} = NativePager.useHandler(handlers)
  let events = ["onPageScroll", "onPageScrollStateChanged", "onPageSelected"]
  NativePager.useEvent(@directive("'worklet'") event => {
    let {onPageScroll, onPageScrollStateChanged, onPageSelected} = handlers
    let name = NativePager.eventName(event)
    if name->String.endsWith("onPageScroll") {
      onPageScroll(event)
    } else if name->String.endsWith("onPageScrollStateChanged") {
      onPageScrollStateChanged(event)
    } else if name->String.endsWith("onPageSelected") {
      onPageSelected(event)
    }
  }, events, doDependenciesDiffer)
}

@inline(never) let readVideoUpdate = () => BlueskyVideo.updateActiveVideoViewAsync

@react.componentWithProps
let make = (
  {
    ?ref,
    ?initialPage,
    renderTabBar,
    ?onTabPressed,
    ?onPageSelected,
    ?onPageScrollStateChanged,
    ?testID,
    ?children,
  }: props,
) => {
  let initialPage = initialPage->Option.getOr(0)
  let (selectedPage, setSelectedPage) = ReactState.useIntState(initialPage)
  let pagerView = React.useRef(Null.null)
  let (isIdle, setIsIdle) = ReactState.useBoolState(true)
  let setDrawerSwipeDisabled = ShellState.useSetDrawerSwipeDisabled()
  ReactNavigation.useFocusEffectOptionalCleanup(React.useCallback3(() => {
      let canSwipeDrawer = selectedPage === 0 && isIdle
      setDrawerSwipeDisabled(!canSwipeDrawer)
      Some(() => setDrawerSwipeDisabled(false))
    }, (setDrawerSwipeDisabled, selectedPage, isIdle)))
  ReactState.useImperativeHandleEveryRenderRef(
    ref->Option.getOr(ReactRef.Undefined),
    (): handle => {
      setPage: index =>
        switch pagerView.current {
        | Null.Value(pager) => NativePager.setPage(pager, index)
        | _ => ()
        },
    },
  )
  let onPageSelectedJSThread = React.useCallback2(nextPosition => {
    setSelectedPage(nextPosition)
    onPageSelected->Option.forEach(callback => callback(nextPosition))
    ()
  }, (setSelectedPage, onPageSelected))
  let onTabBarSelect = React.useCallback2(index => {
    onTabPressed->Option.forEach(callback => callback(index))
    switch pagerView.current {
    | Null.Value(pager) => NativePager.setPage(pager, index)
    | _ => ()
    }
  }, (pagerView, onTabPressed))
  let dragState = Reanimated.useSharedValue(#idle)
  let dragProgress = Reanimated.useSharedValue(Int.toFloat(selectedPage))
  let didInit = Reanimated.useSharedValue(false)
  let pagerFade = UsePagerFade.usePagerFade(dragProgress)
  let updateVideo = readVideoUpdate()
  let handlePageScroll = usePagerHandlers({
    onPageScroll: @directive("'worklet'") event => {
      if Reanimated.get(didInit) {
        Reanimated.set(
          dragProgress,
          NativePager.offset(event) + Int.toFloat(NativePager.position(event)),
        )
      }
    },
    onPageScrollStateChanged: @directive("'worklet'") event => {
      let state = NativePager.pageScrollState(event)
      Reanimated.scheduleOnRN1(setIsIdle, state === #idle)
      if state === #idle {
        Reanimated.scheduleOnRNReturning(updateVideo)
      }
      if !(Reanimated.get(dragState) === #idle && state === #settling) {
        Reanimated.set(dragState, state)
        switch onPageScrollStateChanged {
        | Some(callback) => callback(state)
        | None => ()
        }
      }
    },
    onPageSelected: @directive("'worklet'") event => {
      let position = NativePager.position(event)
      if !Reanimated.get(didInit) {
        Reanimated.set(dragProgress, Int.toFloat(position))
      }
      Reanimated.set(didInit, true)
      Reanimated.scheduleOnRN1(onPageSelectedJSThread, position)
    },
  })
  <NativeView
    ?testID
    style={NativeStyle.Array([RescriptUi.flex1, RescriptUi.native(RescriptUi.overflowHidden)])}
  >
    {renderTabBar({selectedPage, onSelect: onTabBarSelect, dragProgress, dragState})}
    <DrawerGestureRequireFail>
      <AnimatedPager
        ref=pagerView
        style={NativeStyle.Array([RescriptUi.flex1, pagerFade.style])}
        initialPage
        onLayout=pagerFade.onLayout
        onPageScroll=handlePageScroll
      >
        {children->Option.getOr(React.null)}
      </AnimatedPager>
    </DrawerGestureRequireFail>
  </NativeView>
}

let \"Pager" = make
