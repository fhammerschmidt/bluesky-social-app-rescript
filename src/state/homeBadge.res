let stateContext = React.createContext(false)
ReactState.setContextDisplayName(stateContext, "HomeBadgeStateContext")
let apiContext = React.createContext((_: bool) => ())
ReactState.setContextDisplayName(apiContext, "HomeBadgeApiContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module ApiProvider = {
  let make = React.Context.provider(apiContext)
}

@react.component
let make = (~children=?) => {
  let (state, setState) = ReactState.useBoolState(false)
  <StateProvider value=state>
    <ApiProvider value=setState>{children->Option.getUnsafe}</ApiProvider>
  </StateProvider>
}

let \"Provider" = make
let useHomeBadge = () => React.useContext(stateContext)
let useSetHomeBadge = () => React.useContext(apiContext)
