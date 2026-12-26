module Style = NativeStyle
module Ui = AccountSecurityUi
type props = {control: BadgeUi.dialogControl}

let \"DisableEmail2FADialog" = React.component(({control}: props) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
  let pdsClient = AccountDataDialogsUi.usePdsClient()
  let {refreshSession} = Ui.useSessionApi()
  let (stage, setStage) = ReactState.useVariantState(#Email)
  let (confirmationCode, setConfirmationCode) = ReactState.useStringState("")
  let (isProcessing, setIsProcessing) = ReactState.useBoolState(false)
  let (error, setError) = ReactState.useStringState("")
  let onSendEmail = () => {
    setError("")
    setIsProcessing(true)
    NativeControl.createAwaitGuard(
      () => RescriptAtproto.Client.callWithoutParams(pdsClient, Ui.requestEmailUpdate),
      () => {
        setStage(#ConfirmCode)
        setIsProcessing(false)
      },
      reason => {
        setError(SettingsUtilityUi.cleanError(JsValue.toUnknown(JsPromise.stringify(reason))))
        setIsProcessing(false)
      },
    )()
  }
  let errorHandler = reason => {
    if Ui.matchError(reason, Ui.updateEmail) === Some("InvalidToken") {
      setError(l(Lingui.msgTag`Invalid 2FA confirmation code.`))
    } else {
      setError(Ui.cleanError(reason))
    }
    setIsProcessing(false)
  }
  let onConfirmDisable = () => {
    setError("")
    setIsProcessing(true)
    switch currentAccount->Option.flatMap(Ui.accountEmail) {
    | Some(email) if JsValue.isTruthy(email) =>
      NativeControl.createAwaitPairGuard(
        () => {
          let token = String.trim(confirmationCode)
          let token = switch Password.checkAndFormatResetCode(token) {
          | Password.Valid(formatted) => formatted
          | Invalid => token
          }
          RescriptAtproto.Client.call(
            pdsClient,
            Ui.updateEmail,
            {email, token, emailAuthFactor: false},
          )
        },
        _ => refreshSession(),
        _ => {
          SettingsUtilityUi.showToast(
            l(Lingui.msg({message: "Email 2FA disabled", context: "toast"})),
          )
          BadgeUi.close(control)
          setIsProcessing(false)
        },
        errorHandler,
      )()
    | _ =>
      let close = async () => {
        NativeControl.tryCatchSync(() => {
          BadgeUi.close(control)
          setIsProcessing(false)
        }, errorHandler)
      }
      close()
    }
  }
  let email = currentAccount->Option.flatMap(Ui.accountEmail)
  let emailText = () =>
    switch email {
    | Some(email) if JsValue.isTruthy(email) => email
    | _ => "(no email)"
    }
  let size = gtMobile ? #small : #large
  let buttonRowStyle = Style.Array([
    RescriptUi.gapSm,
    gtMobile
      ? Style.Array([RescriptUi.flexRow, RescriptUi.justifyEnd, RescriptUi.gapMd])
      : Style.False,
  ])
  <Ui.Outer control>
    <ModerationDialogUi.Handle />
    <Ui.ScrollableInner
      accessibilityDescribedBy="dialog-description" accessibilityLabelledBy="dialog-title"
    >
      <NativeView style={Style.Array([RescriptUi.relative, RescriptUi.gapMd, RescriptUi.wFull])}>
        <RescriptUi.Text
          nativeID="dialog-title"
          style={Style.Array([
            RescriptUi.text2xl,
            RescriptUi.fontSemiBold,
            Style.Object(t.atoms.text),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Disable Email 2FA`)}
        </RescriptUi.Text>
        <Ui.Paragraph nativeID="dialog-description">
          {stage == #ConfirmCode
            ? Lingui.trans(
                Lingui.msgTag`An email has been sent to ${Lingui.Text(
                  emailText(),
                )}. It includes a confirmation code which you can enter below.`,
              )
            : Lingui.trans(
                Lingui.msgTag`To disable the email 2FA method, please verify your access to the email address.`,
              )}
        </Ui.Paragraph>
        {JsValue.isTruthy(error) ? <Ui.ErrorMessage message=error /> : ReactElements.undefined}
        {if stage == #Email {
          <NativeView style=buttonRowStyle>
            <Ui.Button
              testID="sendEmailButton"
              variant=#solid
              color=#primary
              size
              onPress=onSendEmail
              label={l(Lingui.msgTag`Send verification email`)}
              disabled=isProcessing
            >
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msgTag`Send verification email`)}
              </BadgeUi.ButtonText>
              {isProcessing
                ? <ModerationDialogUi.ButtonIcon icon=AccountDataDialogsUi.loaderIcon />
                : ReactElements.falseNode}
            </Ui.Button>
            <Ui.Button
              testID="haveCodeButton"
              variant=#ghost
              color=#primary
              size
              onPress={() => setStage(#ConfirmCode)}
              label={l(Lingui.msgTag`I have a code`)}
              disabled=isProcessing
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`I have a code`)}</BadgeUi.ButtonText>
            </Ui.Button>
          </NativeView>
        } else {
          <NativeView>
            <NativeView style={Style.Array([RescriptUi.mbMd])}>
              <TextFieldUi.LabelText>
                {Lingui.trans(Lingui.msgTag`Confirmation code`)}
              </TextFieldUi.LabelText>
              <Ui.TokenField
                testID="confirmationCode"
                autoFocus=true
                value=confirmationCode
                onChangeText=setConfirmationCode
                onSubmitEditing=onConfirmDisable
                editable={!isProcessing}
              />
            </NativeView>
            <NativeView style=buttonRowStyle>
              <Ui.Button
                testID="resendCodeBtn"
                variant=#ghost
                color=#primary
                size
                onPress=onSendEmail
                label={l(Lingui.msgTag`Resend email`)}
                disabled=isProcessing
              >
                <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Resend email`)}</BadgeUi.ButtonText>
              </Ui.Button>
              <Ui.Button
                testID="confirmBtn"
                variant=#solid
                color=#primary
                size
                onPress=onConfirmDisable
                label={l(Lingui.msgTag`Confirm`)}
                disabled=isProcessing
              >
                <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Confirm`)}</BadgeUi.ButtonText>
                {isProcessing
                  ? <ModerationDialogUi.ButtonIcon icon=AccountDataDialogsUi.loaderIcon />
                  : ReactElements.falseNode}
              </Ui.Button>
            </NativeView>
          </NativeView>
        }}
        {!gtMobile && AppEnv.isNative
          ? <NativeView style={Style.Object(dict{"height": JsValue.toUnknown(40)})} />
          : ReactElements.falseNode}
      </NativeView>
    </Ui.ScrollableInner>
  </Ui.Outer>
})

let make = \"DisableEmail2FADialog"
