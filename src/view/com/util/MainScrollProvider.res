module Style = NativeStyle

let headerModeContext = React.createContext((Null.null: Null.t<Reanimated.sharedValue<float>>))
ReactState.setContextDisplayName(headerModeContext, "HomeHeaderModeContext")

module HeaderModeContextProvider = {
  let make = React.Context.provider(headerModeContext)
}

module HeaderModeProvider = {
  @react.component
  let make = (~children) => {
    let headerMode = Reanimated.useSharedValue(0.)
    <HeaderModeContextProvider value={Null.make(headerMode)}>{children}</HeaderModeContextProvider>
  }
}

let \"HomeHeaderModeProvider" = HeaderModeProvider.make

let useHomeHeaderMode = () =>
  switch React.useContext(headerModeContext) {
  | Null.Value(headerMode) => headerMode
  | Null =>
    JsExn.throw(JsError.make("useHomeHeaderMode must be used within a HomeHeaderModeProvider"))
  }

let useHomeHeaderTransform = () => {
  let headerMode = useHomeHeaderMode()
  let {headerHeight} = ShellLayout.useShellLayout()
  let {top} = NativeSafeArea.useInsets()
  let headerPinnedHeight = AppEnv.isNative ? top : 0.
  let interpolate = Reanimated.interpolateValue
  let isLiquidGlass = RescriptUi.isLiquidGlass
  Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    let headerModeValue = Reanimated.get(headerMode)
    let height = Reanimated.get(headerHeight)
    let pointerEvents = headerModeValue === 0. ? "auto" : "none"
    let opacity = Math.pow(1. - headerModeValue, ~exp=2.)
    if isLiquidGlass {
      // Offset the top and inverse translation to relayout iOS scroll-edge effects.
      let relayoutOffset = headerModeValue === 0. ? 1. : 0.
      Style.Object(
        dict{
          "top": JsValue.toUnknown(relayoutOffset),
          "pointerEvents": JsValue.toUnknown(pointerEvents),
          "opacity": JsValue.toUnknown(opacity),
          "transform": JsValue.toUnknown([
            {
              "translateY": interpolate(
                headerModeValue,
                [0., 1.],
                [0., headerPinnedHeight - height],
              ) -
              relayoutOffset,
            },
          ]),
        },
      )
    } else {
      Style.Object(
        dict{
          "pointerEvents": JsValue.toUnknown(pointerEvents),
          "opacity": JsValue.toUnknown(opacity),
          "transform": JsValue.toUnknown([
            {
              "translateY": interpolate(
                headerModeValue,
                [0., 1.],
                [0., headerPinnedHeight - height],
              ),
            },
          ]),
        },
      )
    }
  })
}

let emitter = EventEmitter3.make()

let listenToForcedWindowScroll = listener => {
  emitter->EventEmitter3.addListener("forced-scroll", listener)->ignore
  () => emitter->EventEmitter3.removeListener("forced-scroll", listener)->ignore
}

if AppEnv.isWeb {
  BrowserForcedScroll.observeForcedScroll(() =>
    emitter->EventEmitter3.emitEmpty("forced-scroll")->ignore
  )
}

type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) => {
  let {headerHeight} = ShellLayout.useShellLayout()
  let headerMode = useHomeHeaderMode()
  let {top} = NativeSafeArea.useInsets()
  let isNative = AppEnv.isNative
  let headerPinnedHeight = isNative ? top : 0.
  let startDragOffset: Reanimated.sharedValue<Null.t<float>> = Reanimated.useSharedValue(Null.null)
  let startMode: Reanimated.sharedValue<Null.t<float>> = Reanimated.useSharedValue(Null.null)
  let didJustRestoreScroll = Reanimated.useSharedValue(false)
  let withSpring = Reanimated.withSpringAnimatableValue
  let springDefaults = Reanimated.springDefaults
  let interpolate = Reanimated.interpolateValue
  let clamp = Reanimated.clampValue

  let setMode = React.useCallback1(@directive("'worklet'") visible => {
    Reanimated.set(
      headerMode,
      withSpring(
        visible ? 1. : 0.,
        dict{
          ...springDefaults,
          "overshootClamping": JsValue.toUnknown(true),
        },
      ),
    )
  }, [headerMode])

  React.useEffect(() =>
    if AppEnv.isWeb {
      Some(
        listenToForcedWindowScroll(() => {
          Reanimated.set(startDragOffset, Null.null)
          Reanimated.set(startMode, Null.null)
          Reanimated.set(didJustRestoreScroll, true)
        }),
      )
    } else {
      None
    }
  , None)

  let snapToClosestState = React.useCallback5(
    @directive("'worklet'") (event: Reanimated.scrollEvent) => {
      let offsetY = Math.max(0., event.contentOffset["y"])
      if isNative {
        switch Reanimated.get(startDragOffset) {
        | Null.Value(startDragOffsetValue) =>
          let didScrollDown = offsetY > startDragOffsetValue
          Reanimated.set(startDragOffset, Null.null)
          Reanimated.set(startMode, Null.null)
          if offsetY < Reanimated.get(headerHeight) {
            setMode(false)
          } else if didScrollDown {
            setMode(true)
          } else {
            setMode(Math.round(Reanimated.get(headerMode)) === 1.)
          }
        | Null => ()
        }
      }
    },
    (startDragOffset, startMode, setMode, headerMode, headerHeight),
  )

  let onBeginDrag = React.useCallback3(
    @directive("'worklet'") (event: Reanimated.scrollEvent, _) => {
      let offsetY = Math.max(0., event.contentOffset["y"])
      if isNative {
        Reanimated.set(startDragOffset, Null.make(offsetY))
        Reanimated.set(startMode, Null.make(Reanimated.get(headerMode)))
      }
    },
    (headerMode, startDragOffset, startMode),
  )

  let onEndDrag = React.useCallback1(@directive("'worklet'") (event: Reanimated.scrollEvent, _) => {
    if isNative {
      switch event.velocity {
      | Nullable.Value(velocity) if velocity["y"] !== Nullable.make(0.) => ()
      | _ => snapToClosestState(event)
      }
    }
  }, [snapToClosestState])

  let onMomentumEnd = React.useCallback1(@directive("'worklet'") (event, _) => {
    if isNative {
      snapToClosestState(event)
    }
  }, [snapToClosestState])

  let onScroll = React.useCallback7(@directive("'worklet'") (event: Reanimated.scrollEvent, _) => {
    let offsetY = Math.max(0., event.contentOffset["y"])
    if isNative {
      switch (Reanimated.get(startDragOffset), Reanimated.get(startMode)) {
      | (Null.Value(startDragOffsetValue), Null.Value(startModeValue)) =>
        let deltaY = offsetY - startDragOffsetValue
        let hideDistance = Reanimated.get(headerHeight) - headerPinnedHeight
        let progress = interpolate(deltaY, [-hideDistance, hideDistance], [-1., 1.])
        let newValue = clamp(startModeValue + progress, 0., 1.)
        if newValue !== Reanimated.get(headerMode) {
          Reanimated.set(headerMode, newValue)
        }
      | _ =>
        if Reanimated.get(headerMode) !== 0. && offsetY < Reanimated.get(headerHeight) {
          setMode(false)
        }
      }
    } else if Reanimated.get(didJustRestoreScroll) {
      Reanimated.set(didJustRestoreScroll, false)
    } else {
      let previous = switch Reanimated.get(startDragOffset) {
      | Null.Value(offset) => offset
      | Null => 0.
      }
      let deltaY = offsetY - previous
      Reanimated.set(startDragOffset, Null.make(offsetY))
      if deltaY < 0. || offsetY < 200. {
        setMode(false)
      } else if deltaY > 0. {
        setMode(true)
      }
    }
  }, (
    headerHeight,
    headerPinnedHeight,
    headerMode,
    setMode,
    startDragOffset,
    startMode,
    didJustRestoreScroll,
  ))
  <ScrollContext onBeginDrag onEndDrag onScroll onMomentumEnd>{children}</ScrollContext>
}

let \"MainScrollProvider" = make
