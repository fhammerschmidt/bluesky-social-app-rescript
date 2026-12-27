let stateContext = PreferenceBooleans.createContext(
  "AltTextRequiredStateContext",
  PreferenceBooleans.defaults.requireAltTextEnabled,
)

let setContext = PreferenceBooleans.createContext("AltTextRequiredSetContext", (_: bool) => ())

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (value, setValue) = PreferenceBooleans.useRequired()
  <StateProvider value>
    <SetProvider value=setValue>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useRequireAltTextEnabled = () => React.useContext(stateContext)
let useSetRequireAltTextEnabled = () => React.useContext(setContext)
