module Animated = Bindings.Reanimated
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module T = ComposerDraftTypes

type cancelRef = {onPressCancel: unit => unit}
let useComposerCancelRef = (): React.ref<Null.t<cancelRef>> => React.useRef(Null.null)

type scrollOptions = {scrollViewRef: React.ref<Nullable.t<Animated.scrollView>>, stickyBottom: bool}

type scrollTracker = {
  scrollHandler: Animated.scrollHandler,
  onScrollViewContentSizeChange: (float, float) => unit,
  onScrollViewLayout: Bindings.NativeEvents.layoutEvent => unit,
  topBarAnimatedStyle: Style.t,
  bottomBarAnimatedStyle: Style.t,
}

let scrollTo = Animated.scrollToValue
type dimensions = {newContentOffset?: float, newContentHeight?: float, newScrollViewHeight?: float}
@get external contentHeightValue: dimensions => option<float> = "newContentHeight"
@get external contentOffsetValue: dimensions => option<float> = "newContentOffset"
@get external scrollViewHeightValue: dimensions => option<float> = "newScrollViewHeight"

@get
external borderContrastMedium: RescriptUi.themeAtoms => {"borderColor": string} =
  "border_contrast_medium"

let useScrollTracker = ({scrollViewRef, stickyBottom}: scrollOptions): scrollTracker => {
  let t = RescriptUi.useTheme()
  let contentOffset = Animated.useSharedValue(0.)
  let scrollViewHeight = Animated.useSharedValue(Float.Constants.positiveInfinity)
  let contentHeight = Animated.useSharedValue(0.)
  let timing = Animated.withTimingNoConfigValue
  let interpolateColor = Animated.interpolateColorValue
  let styleSheet = Bindings.NativeApi.StyleSheet.value
  let hasScrolledToTop = Animated.useDerivedValue(@directive("'worklet'") () =>
    timing(contentOffset->Animated.get == 0. ? 1. : 0.)
  )
  let hasScrolledToBottom = Animated.useDerivedValue(@directive("'worklet'") () =>
    timing(
      contentHeight->Animated.get -. contentOffset->Animated.get -. 5. <=
        scrollViewHeight->Animated.get
        ? 1.
        : 0.,
    )
  )
  let showHideBottomBorder = React.useCallback3(@directive("'worklet'") (updates: dimensions) => {
    let newContentHeight = updates->contentHeightValue
    let newContentOffset = updates->contentOffsetValue
    let newScrollViewHeight = updates->scrollViewHeightValue
    switch newContentHeight {
    | Some(height) if Type.typeof(height) == #number =>
      contentHeight->Animated.set(Math.floor(height))
    | _ => ()
    }
    switch newContentOffset {
    | Some(offset) if Type.typeof(offset) == #number =>
      contentOffset->Animated.set(Math.floor(offset))
    | _ => ()
    }
    switch newScrollViewHeight {
    | Some(height) if Type.typeof(height) == #number =>
      scrollViewHeight->Animated.set(Math.floor(height))
    | _ => ()
    }
  }, (contentHeight, contentOffset, scrollViewHeight))
  let scrollHandler = Animated.useAnimatedScrollHandler({
    onScroll: @directive("'worklet'") event =>
      showHideBottomBorder({
        newContentOffset: event.contentOffset["y"],
        newContentHeight: event.contentSize.height,
        newScrollViewHeight: event.layoutMeasurement.height,
      }),
  })
  let onScrollViewContentSizeChangeUIThread = React.useCallback6(
    @directive("'worklet'") newContentHeight => {
      let oldContentHeight = contentHeight->Animated.get
      let shouldScrollToBottom =
        stickyBottom &&
        newContentHeight > oldContentHeight &&
        oldContentHeight -. contentOffset->Animated.get -. 100. <= scrollViewHeight->Animated.get
      showHideBottomBorder({newContentHeight: newContentHeight})
      if shouldScrollToBottom {
        scrollTo(scrollViewRef, 0., newContentHeight, true)->ignore
      }
    },
    (
      showHideBottomBorder,
      scrollViewRef,
      contentHeight,
      stickyBottom,
      contentOffset,
      scrollViewHeight,
    ),
  )
  let onScrollViewContentSizeChange = React.useCallback1(
    (_width, height) => Animated.scheduleOnUI1(onScrollViewContentSizeChangeUIThread, height),
    [onScrollViewContentSizeChangeUIThread],
  )
  let onScrollViewLayout = React.useCallback1((evt: Bindings.NativeEvents.layoutEvent) =>
    showHideBottomBorder({
      newScrollViewHeight: evt.nativeEvent.layout.height,
    })
  , [showHideBottomBorder])
  let topBarAnimatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "borderBottomWidth": V.toUnknown(styleSheet.hairlineWidth),
      "borderColor": V.toUnknown(
        interpolateColor(
          hasScrolledToTop->Animated.getDerived,
          [0., 1.],
          [(t.atoms->borderContrastMedium)["borderColor"], "transparent"],
        ),
      ),
    },
  ))
  let bottomBarAnimatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "borderTopWidth": V.toUnknown(styleSheet.hairlineWidth),
      "borderColor": V.toUnknown(
        interpolateColor(
          hasScrolledToBottom->Animated.getDerived,
          [0., 1.],
          [(t.atoms->borderContrastMedium)["borderColor"], "transparent"],
        ),
      ),
    },
  ))
  {
    scrollHandler,
    onScrollViewContentSizeChange,
    onScrollViewLayout,
    topBarAnimatedStyle,
    bottomBarAnimatedStyle,
  }
}

@module("#/env") external isIPad: bool = "IS_IPAD"
@module("#/env") external isIOS: bool = "IS_IOS"
@module("#/env") external isLiquidGlass: bool = "IS_LIQUID_GLASS"

let useKeyboardVerticalOffset = () => {
  let insets = Bindings.NativeSafeArea.useInsets()
  let offset = insets.bottom *. -1.
  if isIPad || !isIOS {
    offset
  } else if isLiquidGlass {
    offset +. insets.top
  } else if insets.top == 20. {
    offset +. 40.
  } else {
    offset +. (insets.top +. 10.)
  }
}

let isEmptyPost = (post: T.post) =>
  post.richtext->Bindings.RichText.text->String.trim->String.length == 0 &&
  !V.isTruthy(post.embed.media) &&
  !V.isTruthy(post.embed.link) &&
  !V.isTruthy(post.embed.quote) &&
  !V.isTruthy(post.poll)

@module("#/lib/appState") external useAppState: unit => string = "useAppState"

let useHideKeyboardOnBackground = () => {
  let appState = useAppState()
  React.useEffect1(() => {
    if isIOS && appState == "inactive" {
      Bindings.NativeApi.Keyboard.dismiss()
    }
    None
  }, [appState])
}

@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isWebSafari: bool = "IS_WEB_SAFARI"

type navigation = {
  scrollViewRef: React.ref<Nullable.t<Animated.scrollView>>,
  scrollIntoView: Bindings.NativeView.node => unit,
  scrollTracker: scrollTracker,
  keyboardVerticalOffset: float,
}

let useComposerScrollNavigation = (
  composerState: T.state,
  textInputRef: React.ref<Nullable.t<ComposerTextInputUi.api>>,
  stickyBottom,
): navigation => {
  let scrollViewRef = Animated.useAnimatedRef()
  let scrollIntoView = target => {
    if isWeb {
      switch Bindings.NativeView.scrollIntoViewMethod(target) {
      | Some(method) =>
        method->Bindings.NativeView.callScrollIntoView(target, {behavior: #smooth, block: #center})
      | None => ()
      }
    } else {
      switch scrollViewRef.current {
      | Nullable.Value(scrollView) if V.isTruthy(scrollView) =>
        switch Animated.getInnerViewRef(scrollView) {
        | Nullable.Value(content) if V.isTruthy(content) =>
          target->Bindings.NativeView.measureLayout(content, (_x, y, _width, height) => {
            scrollView->Animated.measure((_x2, _y2, _width2, viewportHeight) =>
              scrollView->Animated.scrollToOffset({
                y: Math.max(0., y +. height /. 2. -. viewportHeight /. 2.),
                animated: true,
              })
            )
          })
        | _ => ()
        }
      | _ => ()
      }
    }
  }
  React.useEffect1(() => {
    if composerState.mutableNeedsFocusActive {
      composerState.mutableNeedsFocusActive = false
      if !isAndroid {
        switch textInputRef.current {
        | Nullable.Value(input) => input->(value => value.ComposerTextInputUi.focus())
        | _ => ()
        }
      }
    }
    None
  }, [composerState])
  React.useEffect1(() => {
    if isWebSafari {
      switch scrollViewRef.current {
      | Nullable.Value(scrollView) =>
        switch Animated.getScrollableNode(scrollView) {
        | Nullable.Value(el) if V.isTruthy(el) =>
          let onWheel = (event: Bindings.BrowserMedia.wheelEvent) => {
            if !(Math.abs(event.deltaX) <= Math.abs(event.deltaY)) {
              Bindings.BrowserMedia.preventWheelDefault(event)
            }
          }
          el->Bindings.BrowserMedia.addWheelListener("wheel", onWheel, {passive: false})
          Some(() => el->Bindings.BrowserMedia.removeWheelListener("wheel", onWheel))
        | _ => None
        }
      | _ => None
      }
    } else {
      None
    }
  }, [scrollViewRef])
  let scrollTracker = useScrollTracker({scrollViewRef, stickyBottom})
  let keyboardVerticalOffset = useKeyboardVerticalOffset()
  {scrollViewRef, scrollIntoView, scrollTracker, keyboardVerticalOffset}
}
