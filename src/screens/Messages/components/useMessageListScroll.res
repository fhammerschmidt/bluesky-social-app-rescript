module State = ConvoStateTypes

// A hidden pill never needs a scroll origin. Keep the same boolean discriminant
// used by the remaining TypeScript caller.
@tag("show")
type pill = | @as(false) Hidden({}) | @as(true) Showing({startContentOffset: float})

type args = {
  hasScrolled: bool,
  setHasScrolled: bool => unit,
  flatListRef: ProfileSectionUi.listRef,
  convoState: State.activeState,
  renderItems: array<GroupSystemMessages.item>,
}

type result = {
  newMessagesPill: pill,
  listOpacity: Reanimated.sharedValue<float>,
  footerOpacity: Reanimated.sharedValue<float>,
  inputHeightUI: Reanimated.sharedValue<float>,
  inputHeightJS: float,
  onInputLayout: NativeEvents.layoutEvent => unit,
  pendingSendScroll: React.ref<bool>,
  onContentSizeChange: (float, float) => unit,
  onStartReached: unit => unit,
  onScroll: ScrollContext.handler,
  scrollToEndOnPress: unit => unit,
}

let scrollToOffset = (flatListRef: ProfileSectionUi.listRef, offset, animated) =>
  switch flatListRef.current {
  | Nullable.Value(list) => AddMembersFlowUi.scrollToOffset(list, {offset, animated})
  | _ => ()
  }

let useMessageListScroll = (args: args): result => {
  let {hasScrolled, setHasScrolled, flatListRef, convoState, renderItems} = args
  let (newMessagesPill, dispatchPill) = ReactState.useDataDispatchState(Hidden({}))
  let setNewMessagesPill = ReactState.dispatchValue(dispatchPill)
  let listOpacity = Reanimated.useSharedValue(0.0)

  React.useEffect2(() => {
    listOpacity->Reanimated.set(
      hasScrolled ? Reanimated.withTimingValue(1.0, {duration: 200.0}) : 0.0,
    )
    None
  }, (hasScrolled, listOpacity))
  // Start the GlassView footer at non-zero opacity.
  let footerOpacity = Reanimated.useSharedValue(0.05)
  React.useEffect1(() => {
    footerOpacity->Reanimated.set(Reanimated.withTimingValue(1.0, {duration: 200.0}))
    None
  }, [footerOpacity])

  let inputHeightUI = Reanimated.useSharedValue(0.0)
  let (inputHeightJS, setInputHeightJS) = ReactState.useFloatState(0.0)
  let onInputLayout = React.useCallback1((event: NativeEvents.layoutEvent) => {
    let inputHeight = event.nativeEvent.layout.height
    inputHeightUI->Reanimated.set(inputHeight)
    setInputHeightJS(inputHeight)
  }, [inputHeightUI])

  let isAtBottom = Reanimated.useSharedValue(true)
  let pendingSendScroll = React.useRef(false)
  let sendScrollRaf = React.useRef(0.0)
  let isAtTop = Reanimated.useSharedValue(true)
  let prevContentHeight = React.useRef(0.0)
  let prevItemCount = React.useRef(0)

  // Keep the synchronous re-entry guard distinct from the reactive reveal
  // mirror. An initial negative contentInset scroll cannot prevent scrolling
  // to the first bottom position.
  let hasInitiallyScrolled = React.useRef(false)
  let (didInitialScroll, setDidInitialScroll) = ReactState.useBoolState(false)
  let prevHasScrolled = React.useRef(hasScrolled)
  React.useLayoutEffect1(() => {
    if prevHasScrolled.current && !hasScrolled {
      hasInitiallyScrolled.current = false
      setDidInitialScroll(false)
      pendingSendScroll.current = false
      NativeView.cancelAnimationFrame(sendScrollRaf.current)
      sendScrollRaf.current = 0.0
    }
    prevHasScrolled.current = hasScrolled
    None
  }, [hasScrolled])

  React.useEffect5(() => {
    if (
      !hasScrolled &&
      !convoState.isFetchingHistory &&
      (didInitialScroll || renderItems->Array.length === 0)
    ) {
      let raf = NativeView.requestAnimationFrame(() => setHasScrolled(true))
      Some(() => NativeView.cancelAnimationFrame(raf))
    } else {
      None
    }
  }, (
    convoState.isFetchingHistory,
    hasScrolled,
    didInitialScroll,
    renderItems->Array.length,
    setHasScrolled,
  ))

  let layoutHeight = Reanimated.useSharedValue(0.0)
  let didBackground = React.useRef(false)
  React.useEffect1(() => {
    if convoState.status === #backgrounded {
      didBackground.current = true
    }
    None
  }, [convoState.status])

  // KeyboardChatScrollView's scrollToEnd misses extraContentPadding. An
  // over-large offset clamps to the actual bottom but must fit Android int32.
  let scrollSendToBottom = React.useCallback1(
    () => scrollToOffset(flatListRef, 1e7, true),
    [flatListRef],
  )
  let stopSendScrollBurst = React.useCallback0(() => {
    NativeView.cancelAnimationFrame(sendScrollRaf.current)
    sendScrollRaf.current = 0.0
  })
  let startSendScrollBurst = React.useCallback2(() => {
    stopSendScrollBurst()
    let deadline = Date.now() + 200.0
    let rec tick = () => {
      scrollSendToBottom()
      sendScrollRaf.current = Date.now() < deadline ? NativeView.requestAnimationFrame(tick) : 0.0
    }
    tick()
  }, (scrollSendToBottom, stopSendScrollBurst))
  React.useEffect1(() => Some(stopSendScrollBurst), [stopSendScrollBurst])
  // A foreign incoming append may race our send. Consume the pin only when
  // the tail is our own pending message.
  React.useEffect2(() => {
    if pendingSendScroll.current {
      switch renderItems->Array.get(renderItems->Array.length - 1) {
      | Some(GroupSystemMessages.PendingMessage(_)) =>
        pendingSendScroll.current = false
        startSendScrollBurst()
      | _ => ()
      }
    }
    None
  }, (renderItems, startSendScrollBurst))

  let onContentSizeChange = React.useCallback7((_: float, height: float) => {
    // Web lacks maintainVisibleContentPosition; restore prepended content.
    if AppEnv.isWeb && isAtTop->Reanimated.get && hasScrolled {
      scrollToOffset(flatListRef, height - prevContentHeight.current, false)
    }
    if (
      !hasInitiallyScrolled.current &&
      (renderItems->Array.length > 0 || !convoState.isFetchingHistory)
    ) {
      hasInitiallyScrolled.current = true
      setDidInitialScroll(true)
      scrollToOffset(flatListRef, height, false)
      prevContentHeight.current = height
      prevItemCount.current = renderItems->Array.length
    } else {
      if isAtBottom->Reanimated.get {
        if (
          didBackground.current &&
          hasScrolled &&
          height - prevContentHeight.current > layoutHeight->Reanimated.get - 50.0 &&
          renderItems->Array.length - prevItemCount.current > 1
        ) {
          let offset = prevContentHeight.current - 65.0
          scrollToOffset(flatListRef, offset, true)
          setNewMessagesPill(Showing({startContentOffset: offset}))
        } else {
          scrollToOffset(
            flatListRef,
            height,
            hasScrolled &&
            height > prevContentHeight.current &&
            renderItems->Array.length > prevItemCount.current,
          )
        }
      }
      prevContentHeight.current = height
      prevItemCount.current = renderItems->Array.length
      didBackground.current = false
    }
  }, (
    hasScrolled,
    convoState.isFetchingHistory,
    renderItems->Array.length,
    flatListRef,
    isAtTop,
    isAtBottom,
    layoutHeight,
  ))

  let onStartReached = React.useCallback1(
    () => convoState.fetchMessageHistory()->ignore,
    [convoState],
  )
  let onScroll = React.useCallback4(
    @directive("'worklet'") (event: Reanimated.scrollEvent, _context) => {
      layoutHeight->Reanimated.set(event.layoutMeasurement.height)
      let bottomOffset = event.contentOffset["y"] + event.layoutMeasurement.height
      isAtBottom->Reanimated.set(event.contentSize.height - 100.0 < bottomOffset)
      isAtTop->Reanimated.set(event.contentOffset["y"] <= 1.0)
      switch newMessagesPill {
      | Showing({startContentOffset})
        if event.contentOffset["y"] > startContentOffset + 200.0 || isAtBottom->Reanimated.get =>
        Reanimated.scheduleOnRN1(setNewMessagesPill, Hidden({}))
      | _ => ()
      }
    },
    (layoutHeight, newMessagesPill, isAtBottom, isAtTop),
  )
  let scrollToEndOnPress = React.useCallback1(
    () => scrollToOffset(flatListRef, prevContentHeight.current, true),
    [flatListRef],
  )
  {
    newMessagesPill,
    listOpacity,
    footerOpacity,
    inputHeightUI,
    inputHeightJS,
    onInputLayout,
    pendingSendScroll,
    onContentSizeChange,
    onStartReached,
    onScroll,
    scrollToEndOnPress,
  }
}
