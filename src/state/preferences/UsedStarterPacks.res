let stateContext = PreferenceBooleans.createContext("UsedStarterPacksStateContext", Some(false))
let setContext = PreferenceBooleans.createContext("UsedStarterPacksSetContext", (_: bool) => ())

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) => {
  let (value, setValue) = ReactState.useLazyOptionalBoolState(() =>
    PreferenceBooleans.get(#hasCheckedForStarterPack)
  )
  let set = next => {
    setValue(Some(next))
    PreferenceBooleans.write(#hasCheckedForStarterPack, Some(next))->ignore
  }
  React.useEffect0(() => Some(PreferenceBooleans.onUpdate(#hasCheckedForStarterPack, setValue)))
  <StateProvider value>
    <SetProvider value=set>{children}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useHasCheckedForStarterPack = () => React.useContext(stateContext)
let useSetHasCheckedForStarterPack = () => React.useContext(setContext)
