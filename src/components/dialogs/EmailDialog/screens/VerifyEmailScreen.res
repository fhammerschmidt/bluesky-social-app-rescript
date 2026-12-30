module Style = NativeStyle

type step = Email | Token | Complete
type state = {step: step, progress: EmailDialogProgress.t, token: string}
type action = SetStep(step) | SetProgress(EmailDialogProgress.t) | SetToken(string)

let reducer = (state: state, action) =>
  switch action {
  | SetStep(step) => {...state, step, progress: Ready}
  | SetProgress(progress) => {...state, progress}
  | SetToken(token) => {...state, token, progress: EmailDialogProgress.clearError(state.progress)}
  }

let atom = name => Alf.atoms->Dict.getUnsafe(name)
type props = {config: EmailDialogTypes.screen, showScreen: EmailDialogTypes.screen => unit}

@react.componentWithProps
let make = ({config, showScreen}: props) => {
  let theme = Alf.useTheme(None)
  let {translate: l} = Lingui.useLingui()
  let control = DialogContext.useDialogContext()
  let cleanError = UseCleanError.useCleanError()
  let {currentAccount} = SessionContexts.useSession()
  let (state, dispatch) = React.useReducer(reducer, {step: Email, progress: Ready, token: ""})
  let {
    mutateAsync: requestEmailVerification,
  } = UseRequestEmailVerification.useRequestEmailVerification()
  let {mutateAsync: confirmEmail} = UseConfirmEmail.useConfirmEmail(None)
  let (instructions, onVerify) = switch config {
  | EmailDialogTypes.Verify({?instructions, ?onVerify}) => (instructions, onVerify)
  | _ => (None, None)
  }
  EmailDialogEvents.useOnEmailVerified(() =>
    switch onVerify {
    | Some(onVerify) => onVerify()
    | None => dispatch(SetStep(Complete))
    }
  )
  let fail = (message, fallback, reason) => {
    Logger.logger.error(
      LoggerTypes.Text(message),
      Some(dict{"safeMessage": JsValue.toUnknown(reason)}),
    )
    let {clean} = cleanError(reason)
    let error = switch clean {
    | Some(clean) if JsValue.isTruthy(clean) => clean
    | _ => l(fallback)
    }
    dispatch(SetProgress(Failed(Some(error))))
  }
  let request = NativeControl.createAwaitGuard(
    () => Wait.wait(1000., requestEmailVerification()),
    () => dispatch(SetProgress(Success)),
    reason =>
      fail(
        "EmailDialog: sending verification email failed",
        Lingui.msgTag`Failed to send email, please try again.`,
        reason,
      ),
  )
  let handleRequestEmailVerification = () => {
    dispatch(SetProgress(Pending))
    request()
  }
  let handleConfirmEmail = NativeControl.createSelectedAwaitGuard(() => {
    if !TokenField.isValidCode(Some(state.token)) {
      dispatch(SetProgress(Failed(Some(l(Lingui.msgTag`Please enter a valid code.`)))))
      None
    } else {
      dispatch(SetProgress(Pending))
      Some({
        start: () => Wait.wait(1000., confirmEmail({token: state.token})),
        onSuccess: () => dispatch(SetStep(Complete)),
        onFailure: reason =>
          fail(
            "EmailDialog: confirming email failed",
            Lingui.msgTag`Failed to verify email, please try again.`,
            reason,
          ),
      })
    }
  })
  let success = state.progress === Success
  let pending = state.progress === Pending
  let mutedText = Style.Array([
    atom("text_sm"),
    atom("leading_snug"),
    Style.Object(theme.atoms.text_contrast_medium),
  ])
  let heading = Style.Array([atom("text_xl"), atom("font_bold")])
  let check = () =>
    <NativeControls.StyledText style={Style.Object(dict{"top": JsValue.toUnknown(1)})}>
      {React.jsx(
        SvgIconCheck.\"CheckThick_Stroke2_Corner0_Rounded",
        dict{
          "size": JsValue.toUnknown("sm"),
          "fill": JsValue.toUnknown(theme.palette.positive_500),
        },
      )}
    </NativeControls.StyledText>
  let error = switch EmailDialogProgress.errorMessage(state.progress) {
  | Some(error) => <Admonition kind=#error>{React.string(error)}</Admonition>
  | None => ReactElements.falseNode
  }

  switch state.step {
  | Complete =>
    <NativeView style={Style.Array([atom("gap_lg")])}>
      <NativeView style={Style.Array([atom("gap_sm")])}>
        <Typography style=heading>
          {check()}
          {React.string("  ")}
          {Lingui.trans(Lingui.msgTag`Email verification complete!`)}
        </Typography>
        <Typography style=mutedText>
          {Lingui.trans(
            Lingui.msgTag`You have successfully verified your email address. You can close this dialog.`,
          )}
        </Typography>
      </NativeView>
      <Button
        label={l(Lingui.msgTag`Done`)} size=#large color=#primary onPress={_ => control.close(None)}
      >
        <Button.Text>{Lingui.trans(Lingui.msgTag`Done`)}</Button.Text>
      </Button>
    </NativeView>
  | Email | Token =>
    let account = switch currentAccount {
    | Some(account) => account
    | None => JsExn.throw(NativeControl.typeError("No current account"))
    }
    let emailSpan = () =>
      <NativeControls.StyledText
        style={Style.Array([atom("font_semi_bold"), Style.Object(theme.atoms.text)])}
      >
        {React.null}
      </NativeControls.StyledText>
    let description = switch state.step {
    | Email if success =>
      Lingui.transWithComponents(
        Lingui.optionalTextMsgTag`We sent an email to <0>${account.email}</0> containing a link. Please click on it to complete the email verification process.`,
        dict{"0": emailSpan()},
      )
    | Email =>
      Lingui.transWithComponents(
        Lingui.optionalTextMsgTag`We'll send an email to <0>${account.email}</0> containing a link. Please click on it to complete the email verification process.`,
        dict{"0": emailSpan()},
      )
    | Token =>
      Lingui.transWithComponents(
        Lingui.optionalTextMsgTag`Please enter the code we sent to <0>${account.email}</0> below.`,
        dict{"0": emailSpan()},
      )
    | Complete => React.null
    }
    <NativeView style={Style.Array([atom("gap_lg")])}>
      <NativeView style={Style.Array([atom("gap_sm")])}>
        <Typography style=heading>
          {switch state.step {
          | Email if success =>
            <>
              {check()}
              {React.string("  ")}
              {Lingui.trans(Lingui.msgTag`Email sent!`)}
            </>
          | Email => Lingui.trans(Lingui.msgTag`Verify your email`)
          | Token =>
            Lingui.trans(
              Lingui.msg({
                message: "Verify email code",
                comment: "Dialog title when a user is verifying their email address by entering a code they have been sent",
              }),
            )
          | Complete => React.null
          }}
        </Typography>
        {state.step === Email && !success
          ? <>
              {switch instructions {
              | Some(instructions) =>
                React.array(
                  instructions->Array.mapWithIndex((instruction, i) =>
                    <Typography
                      key={Int.toString(i)}
                      style={Style.Array([
                        atom("italic"),
                        atom("text_sm"),
                        atom("leading_snug"),
                        Style.Object(theme.atoms.text_contrast_medium),
                      ])}
                    >
                      {instruction}
                    </Typography>
                  ),
                )
              | None => React.null
              }}
            </>
          : ReactElements.falseNode}
        <Typography style=mutedText>{description}</Typography>
        {state.step === Email && !success
          ? {
              let {to, onPress: click} = Link.createStaticClick(_ => {
                showScreen(EmailDialogTypes.Update({}))
                NativeEvents.Void
              })
              <Typography style=mutedText>
                {Lingui.transWithComponents(
                  Lingui.msg({message: "If you need to update your email, <0>click here</0>."}),
                  dict{
                    "0": <Link.InlineText
                      label={l(Lingui.msgTag`Click here to update your email`)}
                      to={Link.Path(to)}
                      onPress=click
                    >
                      {React.null}
                    </Link.InlineText>,
                  },
                )}
              </Typography>
            }
          : ReactElements.falseNode}
        {state.step === Email && success
          ? <ResendEmailText onPress=requestEmailVerification />
          : ReactElements.falseNode}
      </NativeView>
      {state.step === Email && !success
        ? <>
            {error}
            <Button.Async
              label={l(Lingui.msgTag`Send verification email`)}
              size=#large
              variant=#solid
              color=#primary
              onPress=handleRequestEmailVerification
              disabled=pending
            >
              <Button.Text>{Lingui.trans(Lingui.msgTag`Send email`)}</Button.Text>
              <Button.Icon
                icon={pending ? Loader.make : SvgIconEnvelope.\"Envelope_Stroke2_Corner0_Rounded"}
              />
            </Button.Async>
          </>
        : React.null}
      {switch state.step {
      | Email =>
        let {to, onPress: click} = Link.createStaticClick(_ => {
          dispatch(SetStep(Token))
          NativeEvents.Void
        })
        <>
          <Divider />
          <Typography style=mutedText>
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
        </>
      | Token =>
        let {to, onPress: click} = Link.createStaticClick(_ => {
          dispatch(SetStep(Email))
          NativeEvents.Void
        })
        let verifyCode = Lingui.msg({
          message: "Verify code",
          context: "action",
          comment: "Button text and accessibility label for action to verify the user's email address using the code entered",
        })
        <>
          <TokenField
            value=state.token
            onChangeText={value => dispatch(SetToken(value))}
            onSubmitEditing=handleConfirmEmail
          />
          {error}
          <Button.Async
            label={l(verifyCode)}
            size=#large
            variant=#solid
            color=#primary
            onPress=handleConfirmEmail
            disabled={!TokenField.isValidCode(Some(state.token)) || pending}
          >
            <Button.Text>{Lingui.trans(verifyCode)}</Button.Text>
            {pending ? <Button.Icon icon=Loader.make /> : ReactElements.falseNode}
          </Button.Async>
          <Divider />
          <Typography style=mutedText>
            {Lingui.transWithComponents(
              Lingui.msg({message: "Don't have a code or need a new one? <0>Click here.</0>"}),
              dict{
                "0": <Link.InlineText
                  label={l(Lingui.msgTag`Click here to restart the verification process.`)}
                  to={Link.Path(to)}
                  onPress=click
                >
                  {React.null}
                </Link.InlineText>,
              },
            )}
          </Typography>
        </>
      | Complete => React.null
      }}
    </NativeView>
  }
}

let \"Verify" = make
