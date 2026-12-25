module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Ui = AccountSecurityUi
type props = {control: BadgeUi.dialogControl}

let \"DisableEmail2FADialog" = React.component(({control}: props) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
  let pdsClient = AccountDataDialogsUi.usePdsClient()
  let {refreshSession} = Ui.useSessionApi()
  let (stage, setStage) = Bindings.ReactState.useVariantState(#Email)
  let (confirmationCode, setConfirmationCode) = Bindings.ReactState.useStringState("")
  let (isProcessing, setIsProcessing) = Bindings.ReactState.useBoolState(false)
  let (error, setError) = Bindings.ReactState.useStringState("")
  let onSendEmail = () => {
    setError("")
    setIsProcessing(true)
    Bindings.NativeControl.createAwaitGuard(
      () => RescriptAtproto.Client.callWithoutParams(pdsClient, Ui.requestEmailUpdate),
      () => {
        setStage(#ConfirmCode)
        setIsProcessing(false)
      },
      reason => {
        setError(
          SettingsUtilityUi.cleanError(
            Bindings.JsValue.toUnknown(Bindings.JsPromise.stringify(reason)),
          ),
        )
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
    | Some(email) if Bindings.JsValue.isTruthy(email) =>
      Bindings.NativeControl.createAwaitPairGuard(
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
        Bindings.NativeControl.tryCatchSync(() => {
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
    | Some(email) if Bindings.JsValue.isTruthy(email) => email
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
      <Bindings.NativeView
        style={Style.Array([RescriptUi.relative, RescriptUi.gapMd, RescriptUi.wFull])}
      >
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
        {Bindings.JsValue.isTruthy(error)
          ? <Ui.ErrorMessage message=error />
          : Bindings.ReactElements.undefined}
        {if stage == #Email {
          <Bindings.NativeView style=buttonRowStyle>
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
                : Bindings.ReactElements.falseNode}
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
          </Bindings.NativeView>
        } else {
          <Bindings.NativeView>
            <Bindings.NativeView style={Style.Array([RescriptUi.mbMd])}>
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
            </Bindings.NativeView>
            <Bindings.NativeView style=buttonRowStyle>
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
                  : Bindings.ReactElements.falseNode}
              </Ui.Button>
            </Bindings.NativeView>
          </Bindings.NativeView>
        }}
        {!gtMobile && Ui.isNative
          ? <Bindings.NativeView
              style={Style.Object(dict{"height": Bindings.JsValue.toUnknown(40)})}
            />
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
    </Ui.ScrollableInner>
  </Ui.Outer>
})

let make = \"DisableEmail2FADialog"
