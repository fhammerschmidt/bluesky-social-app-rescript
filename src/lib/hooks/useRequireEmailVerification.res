let useRequireEmailVerification = () => {
  let {currentAccount} = SessionContexts.useSession()
  let {needsEmailVerification} = EmailVerification.useEmail()
  let requireAuth = SessionContexts.useRequireAuth()
  let emailDialogControl = GlobalDialogControls.useEmailDialogControl()
  let closeAll = SettingsRootUi.useCloseAllActiveElements()
  React.useCallback5((callback: 'arg => unit, ~config: option<EmailDialogTypes.verifyConfig>=?) =>
    arg =>
      switch currentAccount {
      | None => requireAuth(() => JsValue.toUnknown(callback(arg)))
      | Some(_) if needsEmailVerification =>
        NativeApi.Keyboard.dismiss()
        closeAll()
        let {?instructions, ?onVerify, ?onCloseWithoutVerifying}: EmailDialogTypes.verifyConfig =
          config->Option.getOr({})
        emailDialogControl.open_(
          EmailDialogTypes.Verify({?instructions, ?onVerify, ?onCloseWithoutVerifying}),
        )
      | Some(_) => callback(arg)
      }
  , (needsEmailVerification, currentAccount, emailDialogControl, closeAll, requireAuth))
}
