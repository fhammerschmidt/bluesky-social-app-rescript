module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Ui = AccountSecurityUi
type props = {control: BadgeUi.dialogControl}

module Inner = {
  type props = {isProcessing: bool, setIsProcessing: bool => unit}

  let \"Inner" = React.component(({isProcessing, setIsProcessing}: props) => {
    let {translate: l} = Lingui.useLingui()
    let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
    let client = AccountDataDialogsUi.usePdsClient()
    let {logoutCurrentAccount} = Ui.useSessionApi()
    let control = ComposerSettingsUi.useDialogContext()
    let (stage, setStage) = Bindings.ReactState.useVariantState(#RequestCode)
    let (resetCode, setResetCode) = Bindings.ReactState.useStringState("")
    let (newPassword, setNewPassword) = Bindings.ReactState.useStringState("")
    let (error, setError) = Bindings.ReactState.useStringState("")
    let requestTitle = l(Lingui.msgTag`Change your password`)
    let requestMessage = l(
      Lingui.msgTag`If you want to change your password, we will send you a code to verify that this is your account.`,
    )
    let changeTitle = l(Lingui.msgTag`Enter code`)
    let changeMessage = l(
      Lingui.msgTag`Please enter the code you received and the new password you would like to use.`,
    )
    let networkError = () =>
      l(
        Lingui.msgTag`Unable to contact your service. Please check your internet connection and try again.`,
      )
    let onRequestCode = () =>
      switch currentAccount->Option.flatMap(Ui.accountEmail) {
      | Some(email)
        if Bindings.JsValue.isTruthy(email) && Bindings.EmailValidator.validate(email) =>
        setError("")
        setIsProcessing(true)
        Bindings.NativeControl.createAwaitGuard(
          () => RescriptAtproto.Client.call(client, Ui.requestPasswordReset, {email: email}),
          () => {
            setStage(#ChangePassword)
            setIsProcessing(false)
          },
          reason => {
            if Ui.isNetworkError(reason) {
              setError(networkError())
            } else {
              Ui.logError("Failed to request password reset", {safeMessage: reason})
              setError(Ui.cleanError(reason))
            }
            setIsProcessing(false)
          },
        )()
      | _ =>
        setError(l(Lingui.msgTag`Your email appears to be invalid.`))
        Promise.resolve()
      }
    let onChangePassword = () =>
      switch Password.checkAndFormatResetCode(resetCode) {
      | Password.Invalid =>
        setError(
          l(Lingui.msgTag`You have entered an invalid code. It should look like XXXXX-XXXXX.`),
        )
        Promise.resolve()
      | Valid(_) if !Bindings.JsValue.isTruthy(newPassword) =>
        setError(l(Lingui.msgTag`Please enter a password. It must be at least 8 characters long.`))
        Promise.resolve()
      | Valid(_) if String.length(newPassword) < 8 =>
        setError(l(Lingui.msgTag`Password must be at least 8 characters long.`))
        Promise.resolve()
      | Valid(formattedCode) =>
        setError("")
        setIsProcessing(true)
        Bindings.NativeControl.createAwaitGuard(
          () =>
            RescriptAtproto.Client.call(
              client,
              Ui.resetPassword,
              {token: formattedCode, password: newPassword},
            ),
          () => {
            setResetCode("")
            setNewPassword("")
            BadgeUi.closeThen(control, () => {
              logoutCurrentAccount(#Settings)
              Ui.showSuccess(
                l(
                  Lingui.msgTag`Password successfully reset. Please sign in with your new password.`,
                ),
                {kind: #success},
              )
            })
          },
          reason => {
            if Ui.isNetworkError(reason) {
              setError(networkError())
            } else if Ui.matchError(reason, Ui.resetPassword) === Some("InvalidToken") {
              setError(l(Lingui.msgTag`This confirmation code is not valid. Please try again.`))
            } else {
              Ui.logError("Failed to set new password", {safeMessage: reason})
              setError(Ui.cleanError(reason))
            }
            setIsProcessing(false)
          },
        )()
      }
    <BadgeUi.DialogScrollableInner
      label={l(Lingui.msgTag`Change password dialog`)}
      style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400)}))}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.gapXl])}>
        <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
          <RescriptUi.Text style={Style.Array([RescriptUi.fontBold, RescriptUi.text2xl])}>
            {React.string(stage == #RequestCode ? requestTitle : changeTitle)}
          </RescriptUi.Text>
          {Bindings.JsValue.isTruthy(error)
            ? <Bindings.NativeView
                style={Style.Array([RescriptUi.roundedSm, RescriptUi.overflowHidden])}
              >
                <Ui.ErrorMessage message=error />
              </Bindings.NativeView>
            : React.null}
          <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
            {React.string(stage == #RequestCode ? requestMessage : changeMessage)}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.leadingSnug,
              RescriptUi.fontSemiBold,
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`Changing your password will sign you out. You’ll need to sign in again with your new password.`,
            )}
          </RescriptUi.Text>
        </Bindings.NativeView>
        {stage == #ChangePassword
          ? <Bindings.NativeView style={Style.Array([RescriptUi.gapMd])}>
              <Bindings.NativeView>
                <TextFieldUi.LabelText>
                  {Lingui.trans(Lingui.msgTag`Confirmation code`)}
                </TextFieldUi.LabelText>
                <Ui.TokenField value=resetCode onChangeText=setResetCode />
              </Bindings.NativeView>
              <Bindings.NativeView>
                <TextFieldUi.LabelText>
                  {Lingui.trans(Lingui.msgTag`New password`)}
                </TextFieldUi.LabelText>
                <Ui.PasswordField
                  label={l(Lingui.msgTag`New password`)}
                  placeholder={l(Lingui.msgTag`At least 8 characters`)}
                  value=newPassword
                  onChangeText=setNewPassword
                  autoComplete=#"new-password"
                  passwordRules="minlength: 8;"
                />
              </Bindings.NativeView>
            </Bindings.NativeView>
          : Bindings.ReactElements.falseNode}
        <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
          {stage == #RequestCode
            ? <>
                <Ui.Button
                  label={l(Lingui.msgTag`Request code`)}
                  color=#primary
                  size=#large
                  disabled=isProcessing
                  onPress={() => onRequestCode()->ignore}
                >
                  <BadgeUi.ButtonText>
                    {Lingui.trans(Lingui.msgTag`Request code`)}
                  </BadgeUi.ButtonText>
                  {isProcessing
                    ? <ModerationDialogUi.ButtonIcon icon=AccountDataDialogsUi.loaderIcon />
                    : Bindings.ReactElements.falseNode}
                </Ui.Button>
                <Ui.Button
                  label={l(Lingui.msgTag`Already have a code?`)}
                  onPress={() => setStage(#ChangePassword)}
                  size=#large
                  color=#primary_subtle
                  disabled=isProcessing
                >
                  <BadgeUi.ButtonText>
                    {Lingui.trans(Lingui.msgTag`Already have a code?`)}
                  </BadgeUi.ButtonText>
                </Ui.Button>
                {Ui.isNative
                  ? <Ui.Button
                      label={l(Lingui.msgTag`Cancel`)}
                      color=#secondary
                      size=#large
                      disabled=isProcessing
                      onPress={() => BadgeUi.close(control)}
                    >
                      <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Cancel`)}</BadgeUi.ButtonText>
                    </Ui.Button>
                  : Bindings.ReactElements.falseNode}
              </>
            : <>
                <Ui.Button
                  label={l(Lingui.msgTag`Change password`)}
                  color=#primary
                  size=#large
                  disabled=isProcessing
                  onPress={() => onChangePassword()->ignore}
                >
                  <BadgeUi.ButtonText>
                    {Lingui.trans(Lingui.msgTag`Change password`)}
                  </BadgeUi.ButtonText>
                  {isProcessing
                    ? <ModerationDialogUi.ButtonIcon icon=AccountDataDialogsUi.loaderIcon />
                    : Bindings.ReactElements.falseNode}
                </Ui.Button>
                <Ui.Button
                  label={l(Lingui.msgTag`Back`)}
                  color=#secondary
                  size=#large
                  disabled=isProcessing
                  onPress={() => {
                    setResetCode("")
                    setStage(#RequestCode)
                  }}
                >
                  <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Back`)}</BadgeUi.ButtonText>
                </Ui.Button>
              </>}
        </Bindings.NativeView>
      </Bindings.NativeView>
      <ModerationDialogUi.Close />
    </BadgeUi.DialogScrollableInner>
  })

  let make = \"Inner"
}

let \"ChangePasswordDialog" = React.component(({control}: props) => {
  let {height} = Bindings.NativeDimensions.useWindowDimensions()
  let (isProcessing, setIsProcessing) = Bindings.ReactState.useBoolState(false)
  <Ui.OuterWithOptions
    control
    preventDismiss=isProcessing
    nativeOptions={RescriptUi.android(
      Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(height / 2.0)}),
    )}
  >
    <ModerationDialogUi.Handle />
    <Inner isProcessing setIsProcessing />
  </Ui.OuterWithOptions>
})

let make = \"ChangePasswordDialog"
