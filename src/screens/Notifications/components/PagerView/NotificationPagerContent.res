module Style = NativeStyle
module Pager = NotificationPagerContext

type props = {
  children: React.element,
  manageDrawerGesture?: bool,
  scrollEnabled?: bool,
  style?: Style.t,
  testID?: string,
}

module AnimatedPager = {
  let make = NativePager.animatedSource->Reanimated.createAnimatedComponent->React.memo
}

module DrawerGestureRequireFail = {
  @react.component
  let make = (~children) => {
    let drawerGesture = React.useContext(DrawerLayout.gestureContext)
    let pagerGesture = GestureHandler.useNativeGestureWithFailure({requireToFail: drawerGesture})
    <GestureHandler.NativeDetector gesture=pagerGesture>{children}</GestureHandler.NativeDetector>
  }
}

@react.componentWithProps
let make = ({children, ?manageDrawerGesture, ?scrollEnabled, ?style, ?testID}: props) => {
  let manageDrawerGesture = manageDrawerGesture->Option.getOr(false)
  let scrollEnabled = scrollEnabled->Option.getOr(true)
  let {
    initialPage,
    selectedPage,
    dragProgress,
    dragState,
    onPageSelected,
    onPageScrollStateChanged,
  } = Pager.usePagerContext()
  let pagerRef = React.useRef(Null.null)
  let currentPage = React.useRef(initialPage)
  let (isIdle, setIsIdle) = ReactState.useBoolState(true)
  let setDrawerSwipeDisabled = ShellState.useSetDrawerSwipeDisabled()
  let pagerFade = UsePagerFade.usePagerFade(dragProgress)
  ReactNavigation.useFocusEffectOptionalCleanup(React.useCallback4(() =>
      if manageDrawerGesture {
        let canSwipeDrawer = selectedPage === 0 && isIdle
        setDrawerSwipeDisabled(!canSwipeDrawer)
        Some(() => setDrawerSwipeDisabled(false))
      } else {
        None
      }
    , (manageDrawerGesture, setDrawerSwipeDisabled, selectedPage, isIdle)))
  React.useEffect1(() => {
    if selectedPage !== currentPage.current {
      currentPage.current = selectedPage
      switch pagerRef.current {
      | Null.Value(pager) => NativePager.setPage(pager, selectedPage)
      | _ => ()
      }
    }
    None
  }, [selectedPage])
  let handlePageSelected = React.useCallback1(page => {
    currentPage.current = page
    onPageSelected(page)
  }, [onPageSelected])
  let handlePageScrollStateChanged = React.useCallback1(state => {
    setIsIdle(state === #idle)
    onPageScrollStateChanged(state)
  }, [onPageScrollStateChanged])
  let didInit = Reanimated.useSharedValue(false)
  // The original production React Compiler retains this native event worklet
  // between unrelated renders. Keep only the actual captured dependencies.
  let pageScrollWorklet = React.useMemo5(() =>
    @directive("'worklet'") event => {
      let eventName = NativePager.eventName(event)
      if eventName->String.endsWith("onPageScroll") && JsObject.hasProperty(event, "offset") {
        if Reanimated.get(didInit) {
          Reanimated.set(
            dragProgress,
            NativePager.offset(event) + Int.toFloat(NativePager.position(event)),
          )
        }
      } else if (
        eventName->String.endsWith("onPageScrollStateChanged") &&
          JsObject.hasProperty(event, "pageScrollState")
      ) {
        let state = NativePager.pageScrollState(event)
        Reanimated.scheduleOnRN1(handlePageScrollStateChanged, state)
        if !(Reanimated.get(dragState) === #idle && state === #settling) {
          Reanimated.set(dragState, state)
        }
      } else if (
        eventName->String.endsWith("onPageSelected") && JsObject.hasProperty(event, "position")
      ) {
        let position = NativePager.position(event)
        if !Reanimated.get(didInit) {
          Reanimated.set(dragProgress, Int.toFloat(position))
        }
        Reanimated.set(didInit, true)
        Reanimated.scheduleOnRN1(handlePageSelected, position)
      }
    }
  , (didInit, dragProgress, handlePageScrollStateChanged, dragState, handlePageSelected))
  let handlePageScroll = NativePager.useEvent(
    pageScrollWorklet,
    ["onPageScroll", "onPageScrollStateChanged", "onPageSelected"],
    true,
  )
  let content =
    <AnimatedPager
      ref=pagerRef
      testID=?testID
      style={Style.Array([RescriptUi.flex1, style->Option.getOr(Style.Undefined), pagerFade.style])}
      initialPage
      scrollEnabled
      onLayout=pagerFade.onLayout
      onPageScroll=handlePageScroll
    >
      {React.Children.map(children, child =>
        <NativeView.Collapsable collapsable=false style=RescriptUi.flex1>
          {child}
        </NativeView.Collapsable>
      )}
    </AnimatedPager>
  manageDrawerGesture ? <DrawerGestureRequireFail>{content}</DrawerGestureRequireFail> : content
}
