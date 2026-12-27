let useIntentDialogs = IntentDialogState.useIntentDialogs
type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) => {
  let verifyEmailDialogControl = BadgeUi.useDialogControl()
  let (verifyEmailState, setVerifyEmailState) = ReactState.useOptionalDispatchState()
  let groupChatJoinDialogControl = BadgeUi.useDialogControl()
  let (groupChatJoinState, setGroupChatJoinState) = ReactState.useOptionalDispatchState()
  let {hasSession} = SessionAccount.useSession()
  let groupChatLanding = Landing.useActiveGroupChatJoinRequest()
  let setActiveLanding = Landing.useSetActiveLanding()
  let prefetchJoinLinkPreviews = IntentDialogState.usePrefetchJoinLinkPreviews()
  let landingHandledRef = React.useRef(false)
  React.useEffect6(() => {
    switch groupChatLanding {
    | Some(landing) if hasSession && !landingHandledRef.current =>
      landingHandledRef.current = true
      let code = landing.code
      ReactState.dispatchValue(setActiveLanding)(None)
      IntentDialogState.prefetchBeforeOpen(prefetchJoinLinkPreviews, code, () => {
        ReactState.dispatchValue(setGroupChatJoinState)(Some({IntentDialogState.code: code}))
        groupChatJoinDialogControl->BadgeUi.openDialog
      })
    | None => landingHandledRef.current = false
    | _ => ()
    }
    None
  }, (
    hasSession,
    groupChatLanding,
    setActiveLanding,
    setGroupChatJoinState,
    prefetchJoinLinkPreviews,
    groupChatJoinDialogControl,
  ))
  let value: IntentDialogState.t = React.useMemo6((): IntentDialogState.t => {
    verifyEmailDialogControl,
    verifyEmailState,
    setVerifyEmailState: ReactState.dispatchValue(setVerifyEmailState),
    groupChatJoinDialogControl,
    groupChatJoinState,
    setGroupChatJoinState: ReactState.dispatchValue(setGroupChatJoinState),
  }, (
    verifyEmailDialogControl,
    verifyEmailState,
    setVerifyEmailState,
    groupChatJoinDialogControl,
    groupChatJoinState,
    setGroupChatJoinState,
  ))
  <IntentDialogState.Provider value=value>
    {children}
    <VerifyEmailIntentDialog />
    <GroupChatJoinDialog />
  </IntentDialogState.Provider>
}

let \"Provider" = make
