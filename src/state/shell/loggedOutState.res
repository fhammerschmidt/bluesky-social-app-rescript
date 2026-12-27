// Visibility and the requested account are deliberately independent: hiding
// the view doesn't discard the account prefill until explicitly cleared.
type state = {showLoggedOut: bool, requestedAccountSwitchTo: option<string>}
type request = {requestedAccount?: string}

type controls = {
  setShowLoggedOut: bool => unit,
  requestSwitchToAccount: request => unit,
  clearRequestedAccount: unit => unit,
}

let stateContext = React.createContext({showLoggedOut: false, requestedAccountSwitchTo: None})
ReactState.setContextDisplayName(stateContext, "LoggedOutStateContext")

let controlsContext = React.createContext({
  setShowLoggedOut: _ => (),
  requestSwitchToAccount: _ => (),
  clearRequestedAccount: () => (),
})

ReactState.setContextDisplayName(controlsContext, "LoggedOutControlsContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module ControlsProvider = {
  let make = React.Context.provider(controlsContext)
}

type props = {children?: React.element}

let getRequestedAccountFromLanding = (landing, hasSession) =>
  if hasSession {
    None
  } else {
    switch landing {
    | Some(Landing.StarterPack(_)) => Some(AppEnv.isWeb ? "starterpack" : "new")
    | Some(GroupChat(_)) => Some("groupchat")
    | None => None
    }
  }

@react.componentWithProps
let make = ({?children}: props) => {
  let activeLanding = Landing.useActiveLanding()
  let {hasSession} = SessionAccount.useSession()
  let requestedAccount = getRequestedAccountFromLanding(activeLanding, hasSession)
  let (state, setState) = React.useState(() => {
    showLoggedOut: JsValue.isTruthy(requestedAccount),
    requestedAccountSwitchTo: requestedAccount,
  })
  let controls = React.useMemo1(() => {
    setShowLoggedOut: show => setState(state => {...state, showLoggedOut: show}),
    requestSwitchToAccount: ({?requestedAccount}) =>
      setState(_ => {
        showLoggedOut: true,
        requestedAccountSwitchTo: requestedAccount,
      }),
    clearRequestedAccount: () => setState(state => {...state, requestedAccountSwitchTo: None}),
  }, [setState])
  <StateProvider value=state>
    <ControlsProvider value=controls>{children->Option.getOr(React.null)}</ControlsProvider>
  </StateProvider>
}

let \"Provider" = make

let useLoggedOutView = () => React.useContext(stateContext)
let useLoggedOutViewControls = () => React.useContext(controlsContext)
