let stateContext = PreferenceBooleans.createContext(
  "LargeAltBadgeStateContext",
  PersistedStore.defaults.largeAltBadgeEnabled,
)

let setContext = PreferenceBooleans.createContext("LargeAltBadgeSetContext", (_: option<bool>) =>
  ()
)

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (value, setValue) = PreferenceBooleans.useOptional(PersistedSchema.Key.largeAltBadgeEnabled)
  <StateProvider value>
    <SetProvider value=setValue>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useLargeAltBadgeEnabled = () => React.useContext(stateContext)
let useSetLargeAltBadgeEnabled = () => React.useContext(setContext)
