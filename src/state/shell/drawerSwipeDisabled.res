let stateContext = React.createContext(false)
ReactState.setContextDisplayName(stateContext, "DrawerSwipeDisabledStateContext")
let setContext = React.createContext((_: bool) => ())
ReactState.setContextDisplayName(setContext, "DrawerSwipeDisabledSetContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (state, setState) = ReactState.useBoolState(false)
  <StateProvider value=state>
    <SetProvider value=setState>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useIsDrawerSwipeDisabled = () => React.useContext(stateContext)
let useSetDrawerSwipeDisabled = () => React.useContext(setContext)
