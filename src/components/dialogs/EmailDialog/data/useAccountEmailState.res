type state = {isEmailVerified: bool, email2FAEnabled: bool}
let accountEmailStateQueryKey = ["accountEmailState"]

let useAccountEmailState = () => {
  // The account reducer, not the unmodifiable PasswordSession fields, is authoritative.
  let {currentAccount} = SessionContexts.useSession()
  let {partialRefreshSession} = SessionContexts.useSessionApi()
  let emailVerified = account =>
    account
    ->Option.flatMap((account: SessionAccount.t) => account.emailConfirmed)
    ->Option.getOr(false)
  let (prevIsEmailVerified, setPrevEmailIsVerified) = ReactState.useBoolState(
    emailVerified(currentAccount),
  )
  let state = React.useMemo1(() => {
    isEmailVerified: emailVerified(currentAccount),
    email2FAEnabled: currentAccount
    ->Option.flatMap(account => account.emailAuthFactor)
    ->Option.getOr(false),
  }, [currentAccount])
  ReactQuery.useEnabledFocusQuery({
    enabled: currentAccount->Option.isSome,
    refetchOnWindowFocus: !prevIsEmailVerified,
    queryKey: accountEmailStateQueryKey,
    queryFn: async () => {
      await partialRefreshSession()
      Null.null
    },
  })->ignore
  React.useEffect2(() => {
    if state.isEmailVerified && !prevIsEmailVerified {
      setPrevEmailIsVerified(true)
      EmailDialogEvents.emitEmailVerified()
    } else if !state.isEmailVerified && prevIsEmailVerified {
      setPrevEmailIsVerified(false)
    }
    None
  }, (state, prevIsEmailVerified))
  state
}
