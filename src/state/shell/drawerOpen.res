type scopes = {disableScope: [#global] => unit, enableScope: [#global] => unit}
@module("#/lib/hotkeys") external useHotkeysContext: unit => scopes = "useHotkeysContext"
let stateContext = React.createContext(false)
ReactState.setContextDisplayName(stateContext, "DrawerOpenStateContext")
let setContext = React.createContext((_: bool) => ())
ReactState.setContextDisplayName(setContext, "DrawerOpenSetContext")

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
  let {disableScope, enableScope} = useHotkeysContext()
  let setDrawerOpen = React.useCallback2(open_ => {
    if open_ {
      disableScope(#global)
    } else {
      enableScope(#global)
    }
    setState(open_)
  }, (disableScope, enableScope))
  <StateProvider value=state>
    <SetProvider value=setDrawerOpen>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useIsDrawerOpen = () => React.useContext(stateContext)
let useSetDrawerOpen = () => React.useContext(setContext)
