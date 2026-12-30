type loggedIn = {logContext: SessionContextTypes.loginContext, withPassword: bool}

type result = {
  onPressSwitchAccount: (SessionAccount.t, SessionContextTypes.loginContext) => promise<unit>,
  pendingDid: Null.t<string>,
}

let useAccountSwitcher = (): result => {
  let analytics = PostUi.useAnalytics()
  let (pendingDid, setPendingDid) = ReactState.useNullStringState(Null.null)
  let {translate} = Lingui.useLingui()
  let {resumeSession} = SessionContexts.useSessionApi()
  let {requestSwitchToAccount} = LoggedOutState.useLoggedOutViewControls()

  let onPressSwitchAccount = React.useCallback5((account: SessionAccount.t, logContext) => {
    if JsValue.isTruthy(pendingDid) {
      // Ignore a concurrent switch; the session API cannot handle the race.
      Promise.resolve()
    } else {
      let prompt = () => {
        requestSwitchToAccount({requestedAccount: account.did})
        Toast.show(
          React.string(translate(Lingui.msgTag`Please sign in as @${Lingui.Text(account.handle)}`)),
          Some({kind: #warning}),
        )
      }
      let onFailure = reason => {
        Logger.logger.error(
          LoggerTypes.Text("switch account: selectAccount failed"),
          Some({"message": JsPromise.rawMessage(reason)}),
        )
        prompt()
      }
      let finish = () => setPendingDid(Null.null)
      if JsValue.isTruthy(account.accessJwt) {
        NativeControl.createSelectedAwaitGuardAfter(_ => Some({
          start: () => {
            setPendingDid(Null.make(account.did))

            // Reset the URL before the account switch unmounts navigation.
            if AppEnv.isWeb {
              BrowserNavigation.pushNullHistoryEntry("", "/")
            }
            resumeSession(account, Some(true))
          },
          onSuccess: () => {
            PostUi.metricPayload(
              analytics,
              "account:loggedIn",
              ({logContext, withPassword: false}: loggedIn),
            )
            Toast.show(
              React.string(translate(Lingui.msgTag`Signed in as @${Lingui.Text(account.handle)}`)),
              None,
            )
          },
          onFailure,
          after: finish,
        }))()
      } else {
        // Missing credentials takes the original synchronous prompt path,
        // without inserting an artificial await or discarding a raw reason.
        let promptWithoutSession = async () => {
          NativeControl.tryCatchSync(() => {
            setPendingDid(Null.make(account.did))
            prompt()
          }, onFailure)
          finish()
        }
        promptWithoutSession()
      }
    }
  }, (translate, analytics, resumeSession, requestSwitchToAccount, pendingDid))
  {onPressSwitchAccount, pendingDid}
}
