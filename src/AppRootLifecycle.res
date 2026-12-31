let useResumeSession = (
  resumeSession: (SessionAccount.t, option<bool>) => promise<unit>,
  setReady: bool => unit,
  warning: string,
) => React.useEffect1(() => {
    let finish = () => setReady(true)
    let launch = NativeControl.createAwaitGuard(
      account =>
        switch account {
        | Some(account) => resumeSession(account, None)
        | None => Analytics.features.init
        },
      finish,
      reason => {
        Logger.logger.warn(warning, Some(dict{"message": JsValue.toUnknown(reason)}))
        finish()
      },
    )
    launch(SessionUtil.readLastActiveAccount())->ignore
    None
  }, [resumeSession])

let useSessionDroppedToast = (translate: Lingui.descriptor => string) =>
  React.useEffect1(
    () => Some(
      Events.listenSessionDropped(() =>
        Toast.showText(
          translate(Lingui.msgTag`Sorry! Your session expired. Please sign in again.`),
          {kind: #info},
        )
      ),
    ),
    [translate],
  )

let useRootReady = () => {
  let (ready, setReady) = ReactState.useBoolState(false)
  React.useEffect0(() => {
    Promise.all3((PersistedStore.init(), GeolocationProvider.resolve(), Analytics.setupDeviceId))
    ->JsPromise.thenDo(_ => setReady(true))
    ->ignore
    None
  })
  ready
}
