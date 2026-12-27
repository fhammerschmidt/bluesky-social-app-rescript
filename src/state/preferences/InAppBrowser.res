let stateContext = PreferenceBooleans.createContext(
  "InAppBrowserStateContext",
  PersistedStore.defaults.useInAppBrowser,
)

let setContext = PreferenceBooleans.createContext("InAppBrowserSetContext", (_: option<bool>) => ())

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (value, setValue) = PreferenceBooleans.useOptional(PersistedSchema.Key.useInAppBrowser)
  <StateProvider value>
    <SetProvider value=setValue>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useInAppBrowser = () => React.useContext(stateContext)
let useSetInAppBrowser = () => React.useContext(setContext)
