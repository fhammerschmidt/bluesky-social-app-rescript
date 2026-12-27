type status = Loading | Success | Failure | Resent
type contentProps = {control: BadgeUi.dialogControl}

@inline(never)
let emailForAccount = account =>
  account->Option.flatMap((account: SessionAccount.t) => account.email)

module Inner = {
  @react.componentWithProps
  let make = ({control: _}: contentProps) => {
    let theme = RescriptUi.useTheme()
    let {gtMobile} = RescriptUi.useBreakpoints()
    let {translate} = Lingui.useLingui()
    let {verifyEmailState} = IntentDialogState.useIntentDialogs()
    let (status, setStatus) = React.useState(() => Loading)
    let (sending, setSending) = React.useState(() => false)
    let client = VerifyEmailIntentUi.usePdsClient()
    let {currentAccount} = SessionAccount.useSession()
    let confirmEmail =
      UseConfirmEmail.useConfirmEmail(
        Some({onSuccess: () => setStatus(_ => Success), onError: () => setStatus(_ => Failure)}),
      )->ReactQuery.variableMutateObserved
    let code = verifyEmailState->Option.map(state => state.code)
    React.useEffect2(() => {
      switch code {
      | Some(code) if code !== "" => confirmEmail({UseConfirmEmail.token: code})
      | _ => ()
      }
      None
    }, (code, confirmEmail))
    let onPressResendEmail = async () => {
      setSending(_ => true)
      await client->RescriptAtproto.Client.callWithoutParams(
        VerifyEmailIntentUi.requestEmailConfirmation,
      )
      setSending(_ => false)
      setStatus(_ => Resent)
    }
    <BadgeUi.DialogScrollableInner
      label={translate(Lingui.msgTag`Verify email dialog`)}
      style={NativeStyle.Array([
        RescriptUi.wFull,
        gtMobile
          ? RescriptUi.web(
              NativeStyle.Object(
                dict{
                  "width": JsValue.toUnknown("auto"),
                  "maxWidth": JsValue.toUnknown(400.0),
                  "minWidth": JsValue.toUnknown(200.0),
                },
              ),
            )
          : NativeStyle.False,
      ])}
    >
      <NativeView.Styled style={NativeStyle.Array([RescriptUi.gapXl])}>
        {switch status {
        | Loading =>
          <NativeView.Styled
            style={NativeStyle.Array([
              RescriptUi.py2xl,
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
            ])}
          >
            <VerifyEmailIntentUi.Loader
              size=#xl fill={RescriptUi.textContrastLow(theme.atoms)->RescriptUi.color}
            />
          </NativeView.Styled>
        | Success =>
          <NativeView.Styled
            style={NativeStyle.Array([
              RescriptUi.gapSm,
              AppEnv.isNative ? RescriptUi.pbXl : NativeStyle.False,
            ])}
          >
            <RescriptUi.Text style={NativeStyle.Array([RescriptUi.fontBold, RescriptUi.text2xl])}>
              {Lingui.trans(Lingui.msgTag`Email Verified`)}
            </RescriptUi.Text>
            <RescriptUi.Text style={NativeStyle.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
              {Lingui.trans(
                Lingui.msgTag`Thanks, you have successfully verified your email address. You can close this dialog.`,
              )}
            </RescriptUi.Text>
          </NativeView.Styled>
        | Failure =>
          <NativeView.Styled style={NativeStyle.Array([RescriptUi.gapSm])}>
            <RescriptUi.Text style={NativeStyle.Array([RescriptUi.fontBold, RescriptUi.text2xl])}>
              {Lingui.trans(Lingui.msgTag`Invalid Verification Code`)}
            </RescriptUi.Text>
            <RescriptUi.Text style={NativeStyle.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
              {Lingui.trans(
                Lingui.msgTag`The verification code you have provided is invalid. Please make sure that you have used the correct verification link or request a new one.`,
              )}
            </RescriptUi.Text>
          </NativeView.Styled>
        | Resent =>
          <NativeView.Styled
            style={NativeStyle.Array([
              RescriptUi.gapSm,
              AppEnv.isNative ? RescriptUi.pbXl : NativeStyle.False,
            ])}
          >
            <RescriptUi.Text style={NativeStyle.Array([RescriptUi.fontBold, RescriptUi.text2xl])}>
              {Lingui.trans(Lingui.msgTag`Email Resent`)}
            </RescriptUi.Text>
            <RescriptUi.Text style={NativeStyle.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
              {Lingui.transWithComponents(
                Lingui.optionalTextMsgTag`We have sent another verification email to <0>${emailForAccount(
                  currentAccount,
                )}</0>.`,
                dict{
                  "0": <RescriptUi.TextSlot
                    style={NativeStyle.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}
                  />,
                },
              )}
            </RescriptUi.Text>
          </NativeView.Styled>
        }}
        {switch status {
        | Failure =>
          <>
            <VerifyEmailIntentUi.Divider />
            <VerifyEmailIntentUi.ResendButton
              label={translate(Lingui.msgTag`Resend Verification Email`)}
              onPress=onPressResendEmail
              color=#secondary_inverted
              size=#large
              disabled=sending
            >
              <VerificationUi.ButtonIcon
                icon={sending
                  ? VerifyEmailIntentUi.loaderIcon
                  : SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"}
              />
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Resend Email`)}</BadgeUi.ButtonText>
            </VerifyEmailIntentUi.ResendButton>
          </>
        | _ => React.null
        }}
      </NativeView.Styled>
      <VerifyEmailIntentUi.DialogClose />
    </BadgeUi.DialogScrollableInner>
  }
}

@react.component
let make = () => {
  let {verifyEmailDialogControl: control} = IntentDialogState.useIntentDialogs()
  <VerifyEmailIntentUi.DialogOuter control>
    <VerifyEmailIntentUi.DialogHandle />
    <Inner control />
  </VerifyEmailIntentUi.DialogOuter>
}

let \"VerifyEmailIntentDialog" = make
