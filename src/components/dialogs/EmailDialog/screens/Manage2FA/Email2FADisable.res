module Style = NativeStyle
type progress = Ready | Pending | Success | Failed
type step = Email | Token
type state = {error: option<string>, step: step, emailStatus: progress, tokenStatus: progress}
type action = SetError(string) | SetStep(step) | SetEmailStatus(progress) | SetTokenStatus(progress)

let reducer = (state: state, action) =>
  switch action {
  | SetError(error) => {...state, error: Some(error), emailStatus: Failed, tokenStatus: Failed}
  | SetStep(step) => {...state, error: None, step}
  | SetEmailStatus(emailStatus) => {...state, error: None, emailStatus}
  | SetTokenStatus(tokenStatus) => {...state, error: None, tokenStatus}
  }

let atom = name => Alf.atoms->Dict.getUnsafe(name)

@react.component
let make = () => {
  let theme = Alf.useTheme(None)
  let {translate: l} = Lingui.useLingui()
  let cleanError = UseCleanError.useCleanError()
  let {currentAccount} = SessionContexts.useSession()
  let {mutateAsync: requestEmailUpdate} = UseRequestEmailUpdate.useRequestEmailUpdate()
  let {mutateAsync: manageEmail2FA} = UseManageEmail2FA.useManageEmail2FA()
  let control = Dialog.useDialogContext()
  let (token, setToken) = ReactState.useStringState("")
  let (state, dispatch) = React.useReducer(
    reducer,
    {error: None, step: Email, emailStatus: Ready, tokenStatus: Ready},
  )
  let sendEmail = NativeControl.createAwaitGuard(
    () => Wait.wait(1000., requestEmailUpdate()),
    () => {
      dispatch(SetEmailStatus(Success))
      Timer.setTimeout(() => dispatch(SetStep(Token)), 1000.)->ignore
    },
    reason => {
      Logger.logger.error(
        LoggerTypes.Text("Manage2FA: email update code request failed"),
        Some(dict{"safeMessage": JsValue.toUnknown(reason)}),
      )
      let {clean} = cleanError(reason)
      dispatch(
        SetError(
          switch clean {
          | Some(clean) if JsValue.isTruthy(clean) => clean
          | _ => l(Lingui.msgTag`Failed to send email, please try again.`)
          },
        ),
      )
    },
  )
  let handleSendEmail = () => {
    dispatch(SetEmailStatus(Pending))
    sendEmail()
  }
  let handleManageEmail2FA = NativeControl.createSelectedAwaitGuard(() => {
    if !TokenField.isValidCode(Some(token)) {
      dispatch(SetError(l(Lingui.msgTag`Please enter a valid code.`)))
      None
    } else {
      dispatch(SetTokenStatus(Pending))
      Some({
        start: () => Wait.wait(1000., manageEmail2FA(UseManageEmail2FA.Disable({token: token}))),
        onSuccess: () => {
          dispatch(SetTokenStatus(Success))
          Timer.setTimeout(() => control.close(None), 1000.)->ignore
        },
        onFailure: reason => {
          Logger.logger.error(
            LoggerTypes.Text("Manage2FA: disable email 2FA failed"),
            Some(dict{"safeMessage": JsValue.toUnknown(reason)}),
          )
          let {clean} = cleanError(reason)
          dispatch(
            SetError(
              switch clean {
              | Some(clean) if JsValue.isTruthy(clean) => clean
              | _ => l(Lingui.msgTag`Failed to update email 2FA settings`)
              },
            ),
          )
        },
      })
    }
  })
  let instructions =
    <Typography
      style={Style.Array([
        atom("text_sm"),
        atom("leading_snug"),
        Style.Object(theme.atoms.text_contrast_medium),
      ])}
    >
      {Lingui.transWithComponents(
        Lingui.optionalTextMsgTag`To disable your email 2FA method, please verify your access to <0>${currentAccount->Option.flatMap(
          account => account.email,
        )}</0>`,
        dict{
          "0": <NativeControls.StyledText style={Style.Array([atom("font_semi_bold")])}>
            {React.null}
          </NativeControls.StyledText>,
        },
      )}
    </Typography>
  let error = switch state.error {
  | Some(error) if JsValue.isTruthy(error) =>
    <Admonition kind=#error>{React.string(error)}</Admonition>
  | _ => ReactElements.falseNode
  }

  <NativeView style={Style.Array([atom("gap_sm")])}>
    <Typography style={Style.Array([atom("text_xl"), atom("font_bold"), atom("leading_snug")])}>
      {Lingui.trans(Lingui.msgTag`Disable email 2FA`)}
    </Typography>
    {switch state.step {
    | Email =>
      let {to, onPress: click} = Link.createStaticClick(_ => {
        dispatch(SetStep(Token))
        NativeEvents.Void
      })
      <>
        {instructions}
        <NativeView style={Style.Array([atom("gap_lg"), atom("pt_sm")])}>
          {error}
          <Button.Async
            label={l(Lingui.msgTag`Send email`)}
            size=#large
            variant=#solid
            color=#primary
            onPress=handleSendEmail
            disabled={state.emailStatus === Pending}
          >
            <Button.Text>{Lingui.trans(Lingui.msgTag`Send email`)}</Button.Text>
            <Button.Icon
              icon={switch state.emailStatus {
              | Pending => Loader.make
              | Success => SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"
              | Ready | Failed => SvgIconEnvelope.\"Envelope_Stroke2_Corner0_Rounded"
              }}
            />
          </Button.Async>
          <Divider />
          <Typography
            style={Style.Array([
              atom("text_sm"),
              atom("leading_snug"),
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {Lingui.transWithComponents(
              Lingui.msg({message: "Have a code? <0>Click here.</0>"}),
              dict{
                "0": <Link.InlineText
                  label={l(Lingui.msgTag`Enter code`)} to={Link.Path(to)} onPress=click
                >
                  {React.null}
                </Link.InlineText>,
              },
            )}
          </Typography>
        </NativeView>
      </>
    | Token =>
      <>
        {instructions}
        <NativeView style={Style.Array([atom("gap_sm"), atom("py_sm")])}>
          <TokenField value=token onChangeText=setToken onSubmitEditing=handleManageEmail2FA />
          <ResendEmailText onPress=handleSendEmail />
        </NativeView>
        {error}
        <Button.Async
          label={l(Lingui.msgTag`Disable 2FA`)}
          size=#large
          variant=#solid
          color=#primary
          onPress=handleManageEmail2FA
          disabled={!TokenField.isValidCode(Some(token)) || state.tokenStatus === Pending}
        >
          <Button.Text>{Lingui.trans(Lingui.msgTag`Disable 2FA`)}</Button.Text>
          {switch state.tokenStatus {
          | Pending => <Button.Icon icon=Loader.make />
          | Success => <Button.Icon icon=SvgIconCheck.\"Check_Stroke2_Corner0_Rounded" />
          | Ready | Failed => React.null
          }}
        </Button.Async>
      </>
    }}
  </NativeView>
}
