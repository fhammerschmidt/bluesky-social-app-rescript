@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"

type value = {
  activeViewId: Null.t<string>,
  setActiveView: string => unit,
  sendViewPosition: (string, float) => unit,
}

let context: React.Context.t<Null.t<value>> = React.createContext(Null.null)
Bindings.ReactState.setContextDisplayName(context, "ActiveVideoWebContext")

module ContextProvider = {
  let make = React.Context.provider(context)
}

type providerProps = {children: React.element}

let \"Provider" = React.component(({children}: providerProps) => {
  if !isWeb {
    JsError.throwWithMessage("ActiveVideoWebContext may only be used on web.")
  }
  let (activeViewId, setActiveViewId) = Bindings.ReactState.useNullStringState(Null.null)
  let activeViewLocationRef = React.useRef(Float.Constants.positiveInfinity)
  let windowHeight = Bindings.NativeDimensions.useWindowDimensions().height
  // Position changes need not render the provider.
  let manuallySetRef = React.useRef(false)
  let activeViewIdRef = React.useRef(activeViewId)
  React.useEffect1(() => {
    activeViewIdRef.current = activeViewId
    None
  }, [activeViewId])

  let setActiveView = React.useCallback1(viewId => {
    setActiveViewId(Null.Value(viewId))
    manuallySetRef.current = true

    // Until the next measurement, assume the manually activated view is visible.
    activeViewLocationRef.current = windowHeight / 2.0
  }, [windowHeight])

  let sendViewPosition = React.useCallback1((viewId, y) => {
    if !isNative {
      let distanceToIdealPosition = yPos => Math.abs(yPos - windowHeight / 2.5)
      let withinViewport = yPos => yPos > 0.0 && yPos < windowHeight
      if Null.Value(viewId) === activeViewIdRef.current {
        activeViewLocationRef.current = y
      } else if (
        distanceToIdealPosition(y) < distanceToIdealPosition(activeViewLocationRef.current)
      ) {
        if !(manuallySetRef.current && withinViewport(activeViewLocationRef.current)) {
          setActiveViewId(Null.Value(viewId))
          activeViewLocationRef.current = y
          manuallySetRef.current = false
        }
      }
    }
  }, [windowHeight])

  let value = React.useMemo3(
    () => Null.Value({activeViewId, setActiveView, sendViewPosition}),
    (activeViewId, setActiveView, sendViewPosition),
  )
  <ContextProvider value>{children}</ContextProvider>
})

type active = {
  active: bool,
  setActive: unit => unit,
  currentActiveView: Null.t<string>,
  sendPosition: float => unit,
}

let useActiveVideoWeb = (): active => {
  let value = switch React.useContext(context) {
  | Null.Value(value) => value
  | Null =>
    JsError.throwWithMessage("useActiveVideoWeb must be used within a ActiveVideoWebProvider")
  }
  let {activeViewId, setActiveView, sendViewPosition} = value
  let id = React.useId()
  {
    active: activeViewId === Null.Value(id),
    setActive: React.useCallback2(() => setActiveView(id), (setActiveView, id)),
    currentActiveView: activeViewId,
    sendPosition: React.useCallback2(y => sendViewPosition(id, y), (sendViewPosition, id)),
  }
}
