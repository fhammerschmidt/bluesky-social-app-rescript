type props = MenuTypes.rootProps
type hoverable = {id: string, rect: ContextMenuContext.measurement, onTouchUp: unit => unit}
type missing = {id: string}
@module("#/logger") @scope("logger") external warn: (string, missing) => unit = "warn"

let springIn: Reanimated.springConfig = {mass: 0.75, damping: 300.0, stiffness: 1200.0}

let springOut: Reanimated.springConfig = {
  mass: if AppEnv.isIos {
    1.25
  } else {
    0.75
  },
  damping: 150.0,
  stiffness: 1000.0,
}

@react.componentWithProps
let make = ({?children}: props) => {
  let haptics = Haptics.useHaptics()
  let (mode, setMode) = ReactState.useDataDispatchState((#full: ContextMenuContext.mode))
  let setMode = ReactState.dispatchValue(setMode)
  let (measurement, setMeasurement) = ReactState.useDataDispatchState(
    (Null.null: Null.t<ContextMenuContext.measurement>),
  )
  let setMeasurement = ReactState.dispatchValue(setMeasurement)
  let returnLocationSV = Reanimated.useSharedValue((Null.null: Null.t<ContextMenuContext.point>))
  let animationSV = Reanimated.useSharedValue(0.0)
  let translationSV = Reanimated.useSharedValue(0.0)
  let isFocused = ReactNavigation.useIsFocused()
  let hoverables = React.useRef(Map.make())
  let hoverablesSV = Reanimated.useSharedValue((dict{}: dict<ContextMenuContext.hoverableTarget>))
  let throttle = React.useRef((None: option<Timer.timeoutId>))
  let (hoveredMenuItem, setHoveredMenuItem) = ReactState.useDataDispatchState(
    (Null.null: Null.t<string>),
  )
  let setHoveredMenuItem = ReactState.dispatchValue(setHoveredMenuItem)

  let onHoverableTouchUp = React.useCallback0(id =>
    switch hoverables.current->Map.get(id) {
    | Some(hoverable) => hoverable.onTouchUp()
    | None => warn("No such hoverable", {id: id})
    }
  )
  let registerHoverable = React.useCallback1((id, rect, onTouchUp) => {
    hoverables.current->Map.set(id, {id, rect, onTouchUp})->ignore
    switch throttle.current {
    | Some(timer) if JsValue.isTruthy(timer) => Timer.clearTimeout(timer)
    | _ => ()
    }
    throttle.current = Some(Timer.setTimeout(() => {
        throttle.current = None
        let targets = hoverables.current->Map.entries->IteratorObject.asIterable->Array.fromIterable
        let entries =
          targets->Array.map(
            ((id, hoverable)) => (id, {ContextMenuContext.id, rect: hoverable.rect}),
          )
        hoverablesSV->Reanimated.set(JsObject.fromEntries(entries))
      }, 1.0))
  }, [hoverablesSV])
  let onCompletedClose = React.useCallback0(() => {
    hoverables.current->Map.clear
    setMeasurement(Null.null)
  })
  let context: ContextMenuContext.state = ReactState.useMemo14((): ContextMenuContext.state => {
    isOpen: measurement !== Null.null && isFocused,
    measurement,
    returnLocationSV,
    animationSV,
    translationSV,
    mode,
    open_: (measurement, mode) => {
      setMeasurement(Null.make(measurement))
      setMode(mode)
      animationSV->Reanimated.set(Reanimated.withSpring(1.0, springIn))
      returnLocationSV->Reanimated.set(Null.null)
    },
    close: () =>
      animationSV->Reanimated.set(
        Reanimated.withSpringFinished(0.0, springOut, @directive("'worklet'") finished => {
          if finished === Some(true) {
            hoverablesSV->Reanimated.set(dict{})
            translationSV->Reanimated.set(0.0)
            // Reset the return location on open, not close, to avoid a flicker.
            Reanimated.scheduleOnRN(onCompletedClose)
          }
        }),
      ),
    registerHoverable,
    hoverablesSV,
    onTouchUpMenuItem: onHoverableTouchUp,
    hoveredMenuItem,
    setHoveredMenuItem: item => {
      if JsValue.isTruthy(item) {
        haptics.selection()
      }
      setHoveredMenuItem(item)
    },
  }, (
    measurement,
    returnLocationSV,
    setMeasurement,
    onCompletedClose,
    isFocused,
    animationSV,
    translationSV,
    hoverablesSV,
    registerHoverable,
    onHoverableTouchUp,
    hoveredMenuItem,
    setHoveredMenuItem,
    haptics,
    mode,
  ))

  React.useEffect1(() =>
    if AppEnv.isAndroid && context.isOpen {
      let listener = NativeApi.BackHandler.addHardwareBackListener(() => {
        context.close()
        true
      })
      Some(() => NativeApi.BackHandler.remove(listener))
    } else {
      None
    }
  , [context])

  React.useEffect1(() =>
    if AppEnv.isIpad && context.isOpen {
      let {width, height} = NativeDimensions.get("window")
      let subscription = NativeDimensions.addWindowChangeListener(({window}) => {
        if window.width != width || window.height != height {
          context.close()
        }
      })
      Some(() => NativeDimensions.remove(subscription))
    } else {
      None
    }
  , [context])

  <ContextMenuContext.Provider value={Null.make(context)}>
    {MenuTypes.children(children)}
  </ContextMenuContext.Provider>
}

let \"Root" = make
