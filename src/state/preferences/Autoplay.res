let stateContext = PreferenceBooleans.createContext(
  "AutoplayStateContext",
  PersistedStore.defaults.disableAutoplay->Option.getOr(false),
)

let setContext = PreferenceBooleans.createContext("AutoplaySetContext", (_: bool) => ())

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (value, setValue) = PreferenceBooleans.useBoolean(PersistedSchema.Key.disableAutoplay)
  <StateProvider value>
    <SetProvider value=setValue>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useAutoplayDisabled = () => React.useContext(stateContext)
let useSetAutoplayDisabled = () => React.useContext(setContext)
