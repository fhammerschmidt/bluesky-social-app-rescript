module Style = NativeStyle

type props = {
  error: string,
  serviceUrl: string,
  serviceDescription: option<RescriptAtproto.Server.describeServer>,
  setError: string => unit,
  setServiceUrl: string => unit,
  onPressBack: unit => unit,
  onEmailSent: unit => unit,
}

@react.componentWithProps
let make = (
  {error, serviceUrl, serviceDescription, setError, setServiceUrl, onPressBack, onEmailSent}: props,
) => {
  let theme = RescriptUi.useTheme()
  let (phase, setPhase) = ReactState.useVariantState(#idle)
  let (email, setEmail) = ReactState.useStringState("")
  let {translate: l} = Lingui.useLingui()
  let processing = phase === #submitting
  let onPressSelectService = React.useCallback0(() => NativeApi.Keyboard.dismiss())
  let submit = NativeControl.createSelectedAwaitGuard(() => {
    if !EmailValidator.validate(email) {
      setError(l(Lingui.msgTag`Your email appears to be invalid.`))
      None
    } else {
      setError("")
      setPhase(#submitting)
      Some(
        (
          {
            start: () =>
              RescriptAtproto.Client.call(
                LexClient.createServiceClient(serviceUrl),
                Service.requestPasswordReset,
                {email: email},
              ),
            onSuccess: () => onEmailSent()->ignore,
            onFailure: reason => {
              LoginResetUi.warn("Failed to request password reset", {"error": reason})
              setPhase(#idle)
              setError(
                NetworkError.isNetworkError(JsValue.toUnknown(reason))
                  ? l(
                      Lingui.msgTag`Unable to contact your service. Please check your Internet connection.`,
                    )
                  : LoginResetUi.cleanError(reason),
              )
            },
          }: NativeControl.awaitSelection<unit>
        ),
      )
    }
  })
  <FormContainer
    testID="forgotPasswordForm" titleText={Lingui.trans(Lingui.msgTag`Reset password`)}
  >
    <NativeView>
      <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`Hosting provider`)}</TextFieldUi.LabelText>
      <HostingProvider
        serviceUrl onSelectServiceUrl=setServiceUrl onOpenDialog=onPressSelectService
      />
    </NativeView>
    <NativeView>
      <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`Email address`)}</TextFieldUi.LabelText>
      <TextFieldUi.Root>
        <TextFieldUi.Icon icon=SvgIconAt.\"At_Stroke2_Corner0_Rounded" />
        <LoginResetUi.EmailInput
          testID="forgotPasswordEmail"
          label={l(Lingui.msgTag`Enter your email address`)}
          autoCapitalize=#none
          autoFocus=true
          autoCorrect=false
          autoComplete=#email
          value=email
          onChangeText=setEmail
          editable={!processing}
          accessibilityHint={l(Lingui.msgTag`Sets email for password reset`)}
        />
      </TextFieldUi.Root>
    </NativeView>
    <RescriptUi.Text
      style={Style.Array([Style.Object(theme.atoms.text_contrast_high), RescriptUi.leadingSnug])}
    >
      {Lingui.trans(
        Lingui.msgTag`Enter the email you used to create your account. We'll send you a "reset code" so you can set a new password.`,
      )}
    </RescriptUi.Text>
    {error !== ""
      ? <LoginResetUi.Admonition kind=#error>{React.string(error)}</LoginResetUi.Admonition>
      : React.null}
    <NativeView
      style={Style.Array([
        RescriptUi.web(Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter])),
        RescriptUi.ptMd,
      ])}
    >
      {AppEnv.isWeb
        ? <>
            <LoginResetUi.Button
              label={l(Lingui.msgTag`Back`)} color=#secondary size=#large onPress=onPressBack
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Back`)}</BadgeUi.ButtonText>
            </LoginResetUi.Button>
            <NativeView style=RescriptUi.flex1 />
          </>
        : React.null}
      {switch serviceDescription {
      | None =>
        <LoginResetUi.Button
          label={l(Lingui.msgTag`Connecting to service...`)}
          size=#large
          color=#secondary
          disabled=true
        >
          <BadgeUi.SizedButtonIcon icon=LoginResetUi.loaderIcon />
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Connecting…`)}</BadgeUi.ButtonText>
        </LoginResetUi.Button>
      | Some(_) =>
        <LoginResetUi.Button
          label={l(Lingui.msgTag`Next`)}
          accessibilityHint={l(Lingui.msgTag`Navigates to the next screen`)}
          color=#primary
          size=#large
          onPress={() => submit()->ignore}
          disabled=processing
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Next`)}</BadgeUi.ButtonText>
          {processing ? <BadgeUi.SizedButtonIcon icon=LoginResetUi.loaderIcon /> : React.null}
        </LoginResetUi.Button>
      }}
    </NativeView>
    <NativeView
      style={Style.Array([
        Style.Object(theme.atoms.border_contrast_medium),
        RescriptUi.borderT,
        RescriptUi.ptXl,
        RescriptUi.mtMd,
        RescriptUi.flexRow,
        RescriptUi.justifyCenter,
      ])}
    >
      <LoginResetUi.Button
        testID="skipSendEmailButton"
        onPress=onEmailSent
        label={l(Lingui.msgTag`Go to next`)}
        accessibilityHint={l(Lingui.msgTag`Navigates to the next screen`)}
        size=#large
        variant=#ghost
        color=#secondary
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Already have a code?`)}</BadgeUi.ButtonText>
      </LoginResetUi.Button>
    </NativeView>
  </FormContainer>
}

let \"ForgotPasswordForm" = make
