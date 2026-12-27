type state = {footerMode: Reanimated.sharedValue<float>}
type setters = {add: unit => unit, subtract: unit => unit}

let stateContext = React.createContext((Null.null: Null.t<state>))
ReactState.setContextDisplayName(stateContext, "MinimalModeStateContext")
let setContext = React.createContext((Null.null: Null.t<setters>))
ReactState.setContextDisplayName(setContext, "MinimalModeSetContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let footerMode = Reanimated.useSharedValue(0.)
  let withSpring = Reanimated.withSpringAnimatableValue
  let springDefaults = Reanimated.springDefaults
  let setModeWorklet = React.useMemo1(() =>
    @directive("'worklet'") visible => {
      footerMode->Reanimated.set(
        withSpring(
          visible ? 1. : 0.,
          dict{
            ...springDefaults,
            "overshootClamping": JsValue.toUnknown(true),
          },
        ),
      )
    }
  , [footerMode])
  let countRef = React.useRef(0.)
  let add = React.useCallback1(() => {
    if countRef.current === 0. {
      setModeWorklet(true)
    }
    countRef.current = countRef.current + 1.
  }, [setModeWorklet])
  let subtract = React.useCallback1(() => {
    if countRef.current === 1. {
      setModeWorklet(false)
    }
    if countRef.current > 0. {
      countRef.current = countRef.current - 1.
    }
  }, [setModeWorklet])
  let setters = React.useMemo2(() => {add, subtract}, (add, subtract))
  let value = React.useMemo1(() => {footerMode: footerMode}, [footerMode])
  <StateProvider value={Null.Value(value)}>
    <SetProvider value={Null.Value(setters)}>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make

let useMinimalShellMode = () =>
  switch React.useContext(stateContext) {
  | Null.Value(context) => context
  | Null =>
    JsExn.throw(JsError.make("useMinimalShellMode must be used within a MinimalModeProvider"))
  }

let useMinimalShellModeSetters = () =>
  switch React.useContext(setContext) {
  | Null.Value(context) => context
  | Null =>
    JsExn.throw(
      JsError.make("useMinimalShellModeSetters must be used within a MinimalModeProvider"),
    )
  }

type enabledProps = {enabled: bool}

let isEnabled = (props: option<enabledProps>) =>
  switch props {
  | Some({enabled}) => enabled
  | None => true
  }

let useEnableMinimalShellMode = props => {
  let enabled = isEnabled(props)
  let setters = useMinimalShellModeSetters()
  React.useEffect2(() =>
    if enabled {
      setters.add()
      Some(() => setters.subtract())
    } else {
      None
    }
  , (enabled, setters))
}

let useEnableMinimalShellModeForScreen = props => {
  let enabled = isEnabled(props)
  let setters = useMinimalShellModeSetters()
  ReactNavigation.useFocusEffectOptionalCleanup(React.useCallback2(() =>
      if enabled {
        setters.add()
        Some(() => setters.subtract())
      } else {
        None
      }
    , (enabled, setters)))
}
