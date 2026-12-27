let stateContext = PreferenceBooleans.createContext(
  "DisableHapticsStateContext",
  PreferenceBooleans.defaults.disableHaptics->Option.getOr(false),
)

let setContext = PreferenceBooleans.createContext("DisableHapticsSetContext", (_: bool) => ())

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (value, setValue) = PreferenceBooleans.useBoolean(#disableHaptics)
  <StateProvider value>
    <SetProvider value=setValue>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useHapticsDisabled = () => React.useContext(stateContext)
let useSetHapticsDisabled = () => React.useContext(setContext)
