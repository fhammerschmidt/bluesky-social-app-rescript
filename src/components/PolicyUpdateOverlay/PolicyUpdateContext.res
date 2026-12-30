type value = {
  state: UsePolicyUpdateState.state,
  setIsReadyToShowOverlay: unit => unit,
}

let context = React.createContext({
  state: {completed: true, complete: () => ()},
  setIsReadyToShowOverlay: () => (),
})

ReactState.setContextDisplayName(context, "PolicyUpdateOverlayContext")
let usePolicyUpdateContext = () => React.useContext(context)

@module("#/components/PolicyUpdateOverlay/config")
external isEnabled: bool = "POLICY_UPDATE_IS_ENABLED"

module ContextProvider = {
  let make = React.Context.provider(context)
}

@react.componentWithProps
let make = ({?children}: Portal.childrenProps) => {
  let {hasSession} = SessionAccount.useSession()
  let (isReadyToShowOverlay, setIsReadyToShowOverlay) = ReactState.useBoolState(false)
  let state = UsePolicyUpdateState.usePolicyUpdateState({
    enabled: isEnabled && isReadyToShowOverlay && hasSession && !AppEnv.isE2e,
  })
  let value = React.useMemo3(() => {
    state,
    setIsReadyToShowOverlay: () => {
      if !isReadyToShowOverlay {
        setIsReadyToShowOverlay(true)
      }
    },
  }, (state, isReadyToShowOverlay, setIsReadyToShowOverlay))
  <PolicyUpdatePortal.ProviderView>
    <ContextProvider value>{children->Option.getOr(ReactElements.undefined)}</ContextProvider>
  </PolicyUpdatePortal.ProviderView>
}

let \"Provider" = make
