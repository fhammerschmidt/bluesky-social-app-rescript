let useEmailDialogControl = () =>
  GlobalDialogControls.useGlobalDialogsControlContext().emailDialogControl

let \"EmailDialogScreenID" = EmailDialogTypes.\"ScreenID"

module Inner = {
  type props = {control: GlobalDialogControls.statefulControl<EmailDialogTypes.screen>}

  @react.componentWithProps
  let make = ({control}: props) => {
    let (screen, dispatch) = ReactState.useLazyDataDispatchState(() => control.value)
    let showScreen = ReactState.dispatchOptionalData(dispatch)
    switch screen {
    | None => React.null
    | Some(EmailDialogTypes.Update(_) as config) => <UpdateEmailScreen config showScreen />
    | Some(Verify(_) as config) => <VerifyEmailScreen config showScreen />
    | Some(VerificationReminder(_) as config) => <VerificationReminder config showScreen />
    | Some(Manage2FA(_) as config) => <Manage2FA config showScreen />
    }
  }
}

@react.component
let make = () => {
  let {translate: l} = Lingui.useLingui()
  let emailDialogControl = useEmailDialogControl()
  let {isEmailVerified} = UseAccountEmailState.useAccountEmailState()
  let onClose = React.useCallback2(() => {
    if !isEmailVerified {
      switch emailDialogControl.value {
      | Some(EmailDialogTypes.Verify({?onCloseWithoutVerifying})) =>
        onCloseWithoutVerifying->Option.forEach(callback => callback())
      | _ => ()
      }
    }
    emailDialogControl.clear()
  }, (isEmailVerified, emailDialogControl))
  <Dialog.OuterView control=emailDialogControl.control onClose>
    <Dialog.HandleView />
    <Dialog.ScrollableInnerView
      label={l(Lingui.msgTag`Make adjustments to email settings for your account`)}
      style=?{Alf.web(NativeStyle.Object(dict{"maxWidth": JsValue.toUnknown(400)}))}
    >
      <Inner control=emailDialogControl />
      <Dialog.CloseView />
    </Dialog.ScrollableInnerView>
  </Dialog.OuterView>
}

let \"EmailDialog" = make
