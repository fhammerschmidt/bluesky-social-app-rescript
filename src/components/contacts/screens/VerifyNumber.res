module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type verificationError = {retryable: bool, isResendError: bool, message: string}

module OTPStatus = {
  type props = {
    error: Null.t<verificationError>,
    isPending: bool,
    isResendingCode: bool,
    isSuccess: bool,
    onResend: unit => unit,
    onRetry: unit => unit,
    lastCodeSentAt: Nullable.t<Date.t>,
  }

  let make = React.component((
    {error, isPending, isResendingCode, isSuccess, onResend, onRetry, lastCodeSentAt}: props,
  ) => {
    let {translate: l} = Lingui.useLingui()
    let t = RescriptUi.useTheme()
    let (time, setTime) = Bindings.ReactState.useFloatState(Date.now())
    React.useEffect0(() => {
      let interval = Bindings.Timer.setInterval(() => setTime(Date.now()), 1000.)
      Some(() => Bindings.Timer.clearInterval(interval))
    })
    let lastTime = switch lastCodeSentAt {
    | Nullable.Value(date) => Date.getTime(date)
    | _ => 0.
    }
    let timeUntilCanResend = Math.max(0., 30000. - (time - lastTime))
    let isWaiting = timeUntilCanResend > 0.
    let defaultColor = RescriptUi.color(t.atoms.text_contrast_medium)
    let (icon, text, textColor, showResendButton, showRetryButton) = if isSuccess {
      (
        Some(SvgIconCircleCheck.\"CircleCheck_Stroke2_Corner0_Rounded"),
        l(Lingui.msgTag`Phone number verified`),
        RescriptUi.positive500(t.palette),
        false,
        false,
      )
    } else if isPending {
      (None, l(Lingui.msgTag`Verifying...`), defaultColor, false, false)
    } else {
      switch error {
      | Null.Value({retryable, isResendError, message}) => (
          Some(SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded"),
          message,
          RescriptUi.negative500(t.palette),
          retryable && isResendError,
          retryable && !isResendError,
        )
      | Null.Null => (None, "", defaultColor, true, false)
      }
    }
    <Bindings.NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.alignCenter])}>
      {text != ""
        ? <Bindings.NativeView
            style={Style.Array([
              RescriptUi.gapXs,
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              isSuccess || isPending ? RescriptUi.mtLg : Style.False,
            ])}
          >
            {switch icon {
            | Some(icon) =>
              React.jsx(
                icon,
                dict{
                  "size": Bindings.JsValue.toUnknown("xs"),
                  "style": Bindings.JsValue.toUnknown(
                    dict{"color": Bindings.JsValue.toUnknown(textColor)},
                  ),
                },
              )
            | None => React.null
            }}
            <RescriptUi.Text
              style={Style.Array([
                Style.Object(dict{"color": Bindings.JsValue.toUnknown(textColor)}),
                RescriptUi.textSm,
                RescriptUi.leadingSnug,
                RescriptUi.textCenter,
              ])}
            >
              {React.string(text)}
            </RescriptUi.Text>
          </Bindings.NativeView>
        : React.string(text)}
      {showRetryButton
        ? <FindContactsSettingsUi.Button
            size=#small
            color=#secondary_inverted
            label={l(Lingui.msgTag`Retry`)}
            onPress=onRetry
            style={Style.Array([RescriptUi.mt2xl])}
          >
            <BadgeUi.SizedButtonIcon
              icon={SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"}
            />
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Retry`)}</BadgeUi.ButtonText>
          </FindContactsSettingsUi.Button>
        : Bindings.ReactElements.falseNode}
      {showResendButton
        ? <FindContactsSettingsUi.Button
            size=#large
            color=#secondary
            variant=#ghost
            label={l(Lingui.msgTag`Resend code`)}
            disabled={isResendingCode || isWaiting}
            onPress=onResend
            style={Style.Array([RescriptUi.mt2xl])}
          >
            {isResendingCode
              ? <BadgeUi.SizedButtonIcon icon=SettingsUtilityUi.loaderIcon />
              : Bindings.ReactElements.falseNode}
            <BadgeUi.ButtonText>
              {isWaiting
                ? Lingui.transWithComponents(
                    Lingui.msgTag`Resend code in <0>00:${Lingui.Text(
                      Numbers.clamp(Math.round(timeUntilCanResend / 1000.), 0., 30.)
                      ->Bindings.JsValue.toString
                      ->String.padStart(2, "0"),
                    )}</0>`,
                    dict{
                      "0": <Bindings.NativeControls.StyledText
                        style={Style.Object(
                          dict{"fontVariant": Bindings.JsValue.toUnknown(["tabular-nums"])},
                        )}
                      >
                        {React.null}
                      </Bindings.NativeControls.StyledText>,
                    },
                  )
                : Lingui.trans(Lingui.msgTag`Resend code`)}
            </BadgeUi.ButtonText>
          </FindContactsSettingsUi.Button>
        : Bindings.ReactElements.falseNode}
    </Bindings.NativeView>
  })
}

type props = ContactDiscoveryUi.SkipScreen.props

let \"VerifyNumber" = React.component(({state, dispatch, context, onSkip}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let client = ListQueryContext.useAppviewClient()
  let gutters = ContactVerificationUi.useGutters((0., #wide))
  let (otpCode, setOtpCode) = Bindings.ReactState.useStringState("")
  let (error, setError) = Bindings.ReactState.useNullRecordState(Null.null)
  let (prevOtpCode, setPrevOtpCode) = Bindings.ReactState.useStringState(otpCode)
  if otpCode !== prevOtpCode {
    setPrevOtpCode(otpCode)
    setError(Null.null)
  }
  let (phoneCountryCode, phoneNumber) = switch state {
  | ContactsFlowState.VerifyNumber({phoneCountryCode, phoneNumber}) => (
      phoneCountryCode,
      phoneNumber,
    )
  | _ => JsError.throwWithMessage("VerifyNumber requires a verification step")
  }
  let phone = React.useMemo2(
    () => PhoneNumber.constructFullPhoneNumber(phoneCountryCode, phoneNumber),
    (phoneCountryCode, phoneNumber),
  )
  let prettyNumber = React.useMemo1(() => PhoneNumber.prettyPhoneNumber(phone), [phone])
  let {mutate: verifyNumber, isPending, isSuccess} = Bindings.ReactQuery.useLifecycleMutation({
    mutationFn: async code => {
      let data = await RescriptAtproto.Client.call(
        client,
        ContactVerificationUi.verifyPhone,
        {code, phone},
      )
      data.token
    },
    onSuccess: async (token, _) => {
      Bindings.Timer.setTimeout(
        () => dispatch(ContactsFlowState.VerifySuccess({payload: {token: token}})),
        1000.,
      )->ignore
      PostUi.metric(
        ax,
        "contacts:phone:phoneVerified",
        dict{"entryPoint": Bindings.JsValue.toUnknown(context)},
      )
    },
    onMutate: () => setError(Null.null),
    onError: reason => {
      setOtpCode("")
      if AccountSecurityUi.isNetworkError(reason) {
        setError(
          Null.make({
            retryable: true,
            isResendError: false,
            message: l(
              Lingui.msgTag`A network error occurred. Please check your internet connection.`,
            ),
          }),
        )
      } else {
        switch AccountSecurityUi.matchError(reason, ContactVerificationUi.verifyPhone) {
        | Some("InvalidCode") =>
          setError(
            Null.make({
              retryable: true,
              isResendError: true,
              message: l(Lingui.msgTag`This code is invalid. Resend to get a new code.`),
            }),
          )
        | Some("InvalidPhone") =>
          setError(
            Null.make({
              retryable: false,
              isResendError: false,
              message: l(
                Lingui.msgTag`The verification provider was unable to send a code to your phone number. Please check your phone number and try again.`,
              ),
            }),
          )
        | Some("RateLimitExceeded") =>
          setError(
            Null.make({
              retryable: true,
              isResendError: false,
              message: l(
                Lingui.msgTag`Too many attempts. Please wait a few minutes and try again.`,
              ),
            }),
          )
        | _ =>
          AccountSecurityUi.logError("Verify phone number failed", {safeMessage: reason})
          setError(
            Null.make({
              retryable: true,
              isResendError: false,
              message: l(
                Lingui.msgTag`An error occurred. ${Lingui.Text(
                  SettingsUtilityUi.cleanError(Bindings.JsValue.toUnknown(reason)),
                )}`,
              ),
            }),
          )
        }
      }
    },
  })
  let {mutate: resendCode, isPending: isResendingCode} = Bindings.ReactQuery.useActionMutation({
    mutationFn: async () => {
      let _ = await RescriptAtproto.Client.call(
        client,
        ContactVerificationUi.startPhoneVerification,
        {phone: phone},
      )
    },
    onSuccess: _ => {
      dispatch(ContactsFlowState.Resend({}))
      SettingsUtilityUi.showToast(l(Lingui.msgTag`A new code has been sent`))
    },
    onMutate: () => {
      setOtpCode("")
      setError(Null.null)
    },
    onError: reason =>
      if AccountSecurityUi.isNetworkError(reason) {
        setError(
          Null.make({
            retryable: true,
            isResendError: true,
            message: l(
              Lingui.msgTag`A network error occurred. Please check your internet connection.`,
            ),
          }),
        )
      } else {
        switch AccountSecurityUi.matchError(reason, ContactVerificationUi.startPhoneVerification) {
        | Some("InvalidPhone") =>
          setError(
            Null.make({
              retryable: false,
              isResendError: true,
              message: l(
                Lingui.msgTag`The verification provider was unable to send a code to your phone number. Please check your phone number and try again.`,
              ),
            }),
          )
        | Some("RateLimitExceeded") =>
          setError(
            Null.make({
              retryable: true,
              isResendError: true,
              message: l(
                Lingui.msgTag`Too many codes sent. Please wait a few minutes and try again.`,
              ),
            }),
          )
        | _ =>
          AccountSecurityUi.logError("Resend failed", {safeMessage: reason})
          setError(
            Null.make({
              retryable: true,
              isResendError: true,
              message: l(
                Lingui.msgTag`An error occurred. ${Lingui.Text(
                  SettingsUtilityUi.cleanError(Bindings.JsValue.toUnknown(reason)),
                )}`,
              ),
            }),
          )
        }
      },
  })
  let onPressBack = ContactsFlowState.useOnPressBackButton()
  <Bindings.NativeView style={Style.Array([RescriptUi.hFull])}>
    <LayoutHeaderUi.Outer noBottomBorder=true>
      <LayoutHeaderUi.BackButton onPress=?onPressBack />
      <LayoutHeaderUi.Content />
      {context == #Onboarding
        ? <FindContactsSettingsUi.Button
            size=#small
            color=#secondary
            variant=#ghost
            label={l(Lingui.msgTag`Skip contact sharing and continue to the app`)}
            onPress=onSkip
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Skip`)}</BadgeUi.ButtonText>
          </FindContactsSettingsUi.Button>
        : <LayoutHeaderUi.Slot />}
    </LayoutHeaderUi.Outer>
    <ContactVerificationUi.Content
      contentContainerStyle={Style.Array([gutters, RescriptUi.ptSm, RescriptUi.flex1])}
      keyboardShouldPersistTaps=#always
    >
      {context == #Onboarding
        ? <OnboardingContactsUi.Position />
        : Bindings.ReactElements.falseNode}
      <RescriptUi.Text style={Style.Array([RescriptUi.fontBold, RescriptUi.text3xl])}>
        {Lingui.trans(Lingui.msgTag`Verify phone number`)}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          Style.Object(t.atoms.text_contrast_medium),
          RescriptUi.leadingSnug,
          RescriptUi.mtSm,
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Enter the 6-digit code sent to ${Lingui.Text(prettyNumber)}`)}
      </RescriptUi.Text>
      <Bindings.NativeView style={Style.Array([RescriptUi.mt2xl])}>
        <OTPInput
          label={l(Lingui.msgTag`Enter 6-digit code that was sent to your phone number`)}
          value=otpCode
          onChange=setOtpCode
          onComplete={Nullable.make(code => verifyNumber(code))}
        />
      </Bindings.NativeView>
      <Bindings.NativeView style={Style.Array([RescriptUi.mtSm])}>
        <OTPStatus
          error
          isPending
          isResendingCode
          isSuccess
          onResend={() => resendCode()}
          onRetry={() => verifyNumber(otpCode)}
          lastCodeSentAt={ContactsFlowState.lastSentAt(state)}
        />
      </Bindings.NativeView>
    </ContactVerificationUi.Content>
  </Bindings.NativeView>
})

let make = \"VerifyNumber"
