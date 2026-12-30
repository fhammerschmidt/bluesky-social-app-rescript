module Style = NativeStyle

type props = {
  error: string,
  serviceUrl: string,
  setError: string => unit,
  onPressBack: unit => unit,
  onPasswordSet: unit => unit,
}

@react.componentWithProps
let make = ({error, serviceUrl, setError, onPressBack, onPasswordSet}: props) => {
  let {translate: l} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let (phase, setPhase) = ReactState.useVariantState(#idle)
  let (resetCode, setResetCode) = ReactState.useStringState("")
  let (password, setPassword) = ReactState.useStringState("")
  let processing = phase === #submitting
  let submit = NativeControl.createSelectedAwaitGuard(() =>
    switch Password.checkAndFormatResetCode(resetCode) {
    | Invalid =>
      setError(l(Lingui.msgTag`You have entered an invalid code. It should look like XXXXX-XXXXX.`))
      PostUi.metricEvent(analytics, MetricEvent.signinPasswordResetFailure, {})
      None
    | Valid(_) if password === "" =>
      setError(l(Lingui.msgTag`Please enter a password.`))
      None
    | Valid(formattedCode) =>
      setError("")
      setPhase(#submitting)
      Some(
        (
          {
            start: () =>
              RescriptAtproto.Client.call(
                LexClient.createServiceClient(serviceUrl),
                Service.resetPassword,
                {token: formattedCode, password},
              ),
            onSuccess: () => {
              onPasswordSet()
              PostUi.metricEvent(analytics, MetricEvent.signinPasswordResetSuccess, {})
            },
            onFailure: reason => {
              LoginResetUi.warn("Failed to set new password", {"error": reason})
              PostUi.metricEvent(analytics, MetricEvent.signinPasswordResetFailure, {})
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
  )
  <FormContainer
    testID="setNewPasswordForm" titleText={Lingui.trans(Lingui.msgTag`Set new password`)}
  >
    <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug, RescriptUi.mbSm])}>
      {Lingui.trans(
        Lingui.msgTag`You will receive an email with a "reset code." Enter that code here, then enter your new password.`,
      )}
    </RescriptUi.Text>
    <NativeView>
      <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`Reset code`)}</TextFieldUi.LabelText>
      <TokenField
        testID="resetCodeInput"
        autoFocus=true
        editable={!processing}
        value=resetCode
        onChangeText=setResetCode
        onFocus={_ => setError("")}
      />
    </NativeView>
    <NativeView>
      <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`New password`)}</TextFieldUi.LabelText>
      <PasswordField
        testID="newPasswordInput"
        label={l(Lingui.msgTag`Enter a password`)}
        returnKeyType=#done
        autoComplete=#"new-password"
        passwordRules="minlength: 8;"
        clearButtonMode=#"while-editing"
        value=password
        onChangeText=setPassword
        onSubmitEditing={_ => submit()->ignore}
        editable={!processing}
        accessibilityHint={l(Lingui.msgTag`Input new password`)}
      />
    </NativeView>
    {error !== ""
      ? <LoginResetUi.Admonition kind=#error>{React.string(error)}</LoginResetUi.Admonition>
      : React.null}
    <NativeView
      style={Style.Array([
        RescriptUi.web(Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter])),
        RescriptUi.ptLg,
      ])}
    >
      {AppEnv.isWeb
        ? <>
            <LoginResetUi.Button
              label={l(Lingui.msgTag`Back`)}
              variant=#solid
              color=#secondary
              size=#large
              onPress=onPressBack
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Back`)}</BadgeUi.ButtonText>
            </LoginResetUi.Button>
            <NativeView style=RescriptUi.flex1 />
          </>
        : React.null}
      <LoginResetUi.Button
        label={l(Lingui.msgTag`Next`)}
        color=#primary
        size=#large
        onPress={() => submit()->ignore}
        disabled=processing
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Next`)}</BadgeUi.ButtonText>
        {processing ? <BadgeUi.SizedButtonIcon icon=LoginResetUi.loaderIcon /> : React.null}
      </LoginResetUi.Button>
    </NativeView>
  </FormContainer>
}

let \"SetNewPasswordForm" = make
