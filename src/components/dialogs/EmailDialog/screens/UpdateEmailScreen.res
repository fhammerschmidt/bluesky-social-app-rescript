module Style = NativeStyle

type step = Email | Token
type emailInput = Unentered | ValidEmail(string) | InvalidEmail(string)
type state = {step: step, progress: EmailDialogProgress.t, email: emailInput, token: string}

type action =
  SetStep(step) | SetProgress(EmailDialogProgress.t) | SetEmail(string) | SetToken(string)

let reducer = (state: state, action) =>
  switch action {
  | SetStep(step) => {...state, step}
  | SetProgress(progress) => {...state, progress}
  | SetEmail(value) =>
    let email = EmailValidator.validate(value) ? ValidEmail(value) : InvalidEmail(value)
    {...state, step: Email, token: "", email}
  | SetToken(token) => {...state, progress: EmailDialogProgress.clearError(state.progress), token}
  }

let atom = name => Alf.atoms->Dict.getUnsafe(name)
type props = {config: EmailDialogTypes.screen, showScreen: EmailDialogTypes.screen => unit}

@react.componentWithProps
let make = (_props: props) => {
  let theme = Alf.useTheme(None)
  let {translate: l} = Lingui.useLingui()
  let cleanError = UseCleanError.useCleanError()
  let {currentAccount} = SessionContexts.useSession()
  let (state, dispatch) = React.useReducer(
    reducer,
    {step: Email, progress: Ready, email: Unentered, token: ""},
  )
  let {mutateAsync: updateEmail} = UseUpdateEmail.useUpdateEmail()
  let {mutateAsync: requestEmailUpdate} = UseRequestEmailUpdate.useRequestEmailUpdate()
  let {
    mutateAsync: requestEmailVerification,
  } = UseRequestEmailVerification.useRequestEmailVerification()
  let email = switch state.email {
  | Unentered => ""
  | ValidEmail(value) | InvalidEmail(value) => value
  }
  let fail = message => dispatch(SetProgress(Failed(Some(message))))
  let sendVerification = async () => {
    try {
      let _ = await requestEmailVerification()
    } catch {
    | _ => ()
    }
  }
  let handleUpdateEmail = NativeControl.createConditionalAwaitChainGuard(
    () => {
      if state.step === Token && !TokenField.isValidCode(Some(state.token)) {
        fail(l(Lingui.msgTag`Please enter a valid code.`))
        false
      } else {
        dispatch(SetProgress(Pending))
        switch state.email {
        | InvalidEmail(_) =>
          fail(l(Lingui.msgTag`Please enter a valid email address.`))
          false
        | _ =>
          let account = switch currentAccount {
          | Some(account) => account
          | None => JsExn.throw(NativeControl.typeError("No current account"))
          }
          if account.email === Some(email) {
            fail(l(Lingui.msgTag`This email is already associated with your account.`))
            false
          } else {
            true
          }
        }
      }
    },
    () => Wait.wait(1000., updateEmail({email, token: state.token})),
    (_, result) =>
      switch result {
      | UseUpdateEmail.TokenRequired(_) =>
        dispatch(SetStep(Token))
        dispatch(SetProgress(Ready))
        None
      | Success(_) =>
        dispatch(SetProgress(Success))
        Some({pending: sendVerification()})
      },
    () => (),
    reason => {
      Logger.logger.error(
        LoggerTypes.Text("EmailDialog: update email failed"),
        Some(dict{"safeMessage": JsValue.toUnknown(reason)}),
      )
      let {clean} = cleanError(reason)
      fail(
        switch clean {
        | Some(clean) if JsValue.isTruthy(clean) => clean
        | _ => l(Lingui.msgTag`Failed to update email, please try again.`)
        },
      )
    },
  )
  let success = state.progress === Success
  let pending = state.progress === Pending
  <NativeView style={Style.Array([atom("gap_lg")])}>
    <Typography style={Style.Array([atom("text_xl"), atom("font_bold")])}>
      {Lingui.trans(Lingui.msgTag`Update your email`)}
    </Typography>
    {currentAccount->Option.flatMap(account => account.emailAuthFactor)->Option.getOr(false)
      ? <Admonition kind=#warning>
          {Lingui.trans(
            Lingui.msgTag`If you update your email address, email 2FA will be disabled.`,
          )}
        </Admonition>
      : ReactElements.falseNode}
    <NativeView style={Style.Array([atom("gap_md")])}>
      <NativeView>
        <Typography
          style={Style.Array([
            atom("pb_sm"),
            atom("leading_snug"),
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Please enter your new email address.`)}
        </Typography>
        <TextFieldUi.Root>
          <TextFieldUi.Icon icon=SvgIconEnvelope.\"Envelope_Stroke2_Corner0_Rounded" />
          <TextField.InputView
            label={l(Lingui.msgTag`New email address`)}
            placeholder={Null.make(l(Lingui.msgTag`alice@example.com`))}
            value=email
            editable={!success}
            onChangeText={value => dispatch(SetEmail(value))}
            keyboardType=#"email-address"
            autoComplete=#email
            autoCapitalize=#none
            onSubmitEditing={_ => handleUpdateEmail()->ignore}
          />
        </TextFieldUi.Root>
      </NativeView>
      {switch state.step {
      | Email => ReactElements.falseNode
      | Token =>
        <>
          <Divider />
          <NativeView>
            <Typography
              style={Style.Array([atom("text_md"), atom("pb_sm"), atom("font_semi_bold")])}
            >
              {Lingui.trans(Lingui.msgTag`Security step required`)}
            </Typography>
            <Typography
              style={Style.Array([
                atom("pb_sm"),
                atom("leading_snug"),
                Style.Object(theme.atoms.text_contrast_medium),
              ])}
            >
              {Lingui.trans(
                Lingui.msgTag`Please enter the security code we sent to your previous email address.`,
              )}
            </Typography>
            <TokenField
              value=state.token
              onChangeText=?{success ? None : Some(token => dispatch(SetToken(token)))}
              onSubmitEditing=handleUpdateEmail
            />
            {!success
              ? <ResendEmailText onPress=requestEmailUpdate style={Style.Array([atom("pt_sm")])} />
              : ReactElements.falseNode}
          </NativeView>
        </>
      }}
      {switch EmailDialogProgress.errorMessage(state.progress) {
      | Some(error) => <Admonition kind=#error>{React.string(error)}</Admonition>
      | None => ReactElements.falseNode
      }}
    </NativeView>
    {if success {
      <>
        <Divider />
        <NativeView style={Style.Array([atom("gap_sm")])}>
          <NativeView style={Style.Array([atom("flex_row"), atom("gap_sm"), atom("align_center")])}>
            {React.jsx(
              SvgIconCheck.\"CheckThick_Stroke2_Corner0_Rounded",
              dict{
                "fill": JsValue.toUnknown(theme.palette.positive_500),
                "size": JsValue.toUnknown("xs"),
              },
            )}
            <Typography style={Style.Array([atom("text_md"), atom("font_bold")])}>
              {Lingui.trans(Lingui.msgTag`Success!`)}
            </Typography>
          </NativeView>
          <Typography style={Style.Array([atom("leading_snug")])}>
            {Lingui.trans(
              Lingui.msgTag`Please click on the link in the email we just sent you to verify your new email address. This is an important step to allow you to continue enjoying all the features of Bluesky.`,
            )}
          </Typography>
        </NativeView>
      </>
    } else {
      <Button.Async
        label={l(Lingui.msgTag`Update email`)}
        size=#large
        variant=#solid
        color=#primary
        onPress=handleUpdateEmail
        disabled={!JsValue.isTruthy(email) ||
        state.step === Token && !TokenField.isValidCode(Some(state.token)) ||
        pending}
      >
        <Button.Text>{Lingui.trans(Lingui.msgTag`Update email`)}</Button.Text>
        {pending ? <Button.Icon icon=Loader.make /> : ReactElements.falseNode}
      </Button.Async>
    }}
  </NativeView>
}

let \"Update" = make
