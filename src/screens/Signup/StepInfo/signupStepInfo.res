module Style = NativeStyle

let sanitizeDate = date =>
  if !JsValue.isTruthy(date) || Float.isNaN(Date.getTime(date)) {
    SignupInfoUi.logDateError(
      "Create account: handled invalid date for birthDate",
      {"hasDate": JsValue.isTruthy(date)},
    )
    Date.make()
  } else {
    date
  }

// Keep lazy chunk imports outside React's render/effect body, as in the original.
@inline(never)
let loadTLDs = () => Tldts.loadCjsModule()

@inline(never)
let preloadViewShot = () => ViewShot.loadModule()

let overAge = (date, minimumAge) =>
  date
  ->Option.map(date => !AgeAssuranceUtil.isUnderAge(Date.toISOString(date), minimumAge))
  ->Option.getOr(true)

let focusInput = ref => ref.React.current->Nullable.toOption->Option.forEach(NativeTextInput.focus)

let focusBirthdate = ref =>
  ref.React.current->Nullable.toOption->Option.forEach(SignupInfoUi.DateField.focus)

type props = {
  onPressBack: unit => unit,
  isServerError: bool,
  refetchServer: unit => unit,
  isLoadingStarterPack: bool,
}

@react.componentWithProps
let make = ({onPressBack, isServerError, refetchServer, isLoadingStarterPack}: props) => {
  let {translate: l} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let {state, dispatch} = SignupState.useSignupContext()
  let preemptivelyCompleteActivePolicyUpdate = SignupInfoUi.usePreemptivelyCompleteActivePolicyUpdate()
  let prevEmailValueRef = React.useRef(state.email)
  let emailInputRef = React.useRef(Nullable.null)
  let passwordInputRef = React.useRef(Nullable.null)
  let birthdateInputRef = React.useRef(Nullable.null)
  let aaRegionConfig = AgeAssuranceUtil.useAgeAssuranceRegionConfigWithFallback()
  let {setDeviceGeolocation} = GeolocationProvider.useDeviceGeolocationApi()
  let locationControl = BadgeUi.useDialogControl()
  let isOverRegionMinAccessAge = overAge(state.dateOfBirth, aaRegionConfig.minAccessAge)
  let isOverAppMinAccessAge = overAge(state.dateOfBirth, AgeAssuranceConstants.minAccessAge)
  let isOverMinAdultAge = overAge(state.dateOfBirth, 18.0)
  let isDeviceGeolocationGranted = GeolocationProvider.useIsDeviceGeolocationGranted()
  let (hasWarnedEmail, setHasWarnedEmail) = ReactState.useBoolState(false)
  let tldtsRef = React.useRef(None)
  React.useEffect0(() => {
    loadTLDs()->Promise.thenResolve(tldts => tldtsRef.current = Some(tldts))->ignore
    preloadViewShot()->ignore
    None
  })
  let onNextPress = () => {
    let {inviteCode, email, password} = state
    let emailChanged = prevEmailValueRef.current !== email
    if !isOverRegionMinAccessAge {
      ()
    } else if (
      state.serviceDescription
      ->Option.map(info => info.inviteCodeRequired === Some(true))
      ->Option.getOr(false) && inviteCode === ""
    ) {
      dispatch(
        SetError({value: l(Lingui.msgTag`Please enter your invite code.`), field: #"invite-code"}),
      )
    } else if email === "" {
      dispatch(SetError({value: l(Lingui.msgTag`Please enter your email.`), field: #email}))
    } else if !EmailValidator.validate(email) {
      dispatch(
        SetError({value: l(Lingui.msgTag`Your email appears to be invalid.`), field: #email}),
      )
    } else {
      let emailNeedsConfirmation = switch (emailChanged, tldtsRef.current) {
      | (true, Some(tldts)) => Email.isEmailMaybeInvalid(email, tldts)
      | _ =>
        if hasWarnedEmail {
          setHasWarnedEmail(false)
        }
        false
      }
      if emailNeedsConfirmation {
        prevEmailValueRef.current = email
        setHasWarnedEmail(true)
        dispatch(
          SetError({
            value: l(
              Lingui.msgTag`Please double-check that you have entered your email address correctly.`,
            ),
          }),
        )
      } else {
        prevEmailValueRef.current = email
        if password === "" {
          dispatch(
            SetError({value: l(Lingui.msgTag`Please choose your password.`), field: #password}),
          )
        } else if String.length(password) < 8 {
          dispatch(
            SetError({
              value: l(Lingui.msgTag`Your password must be at least 8 characters long.`),
              field: #password,
            }),
          )
        } else if Option.isNone(state.dateOfBirth) {
          dispatch(
            SetError({
              value: l(Lingui.msgTag`Please enter your date of birth.`),
              field: #"date-of-birth",
            }),
          )
        } else {
          preemptivelyCompleteActivePolicyUpdate()
          dispatch(Next({}))
          PostUi.metricRaw(
            analytics,
            "signup:nextPressed",
            dict{"activeStep": JsValue.toUnknown(state.activeStep)},
          )->ignore
        }
      }
    }
  }
  let content = switch (state.isLoading || isLoadingStarterPack, state.serviceDescription) {
  | (true, _) =>
    <NativeView style={Style.Array([RescriptUi.alignCenter])}>
      <SignupInfoUi.Loader size=#xl />
    </NativeView>
  | (_, None) => React.null
  | (_, Some(serviceDescription)) =>
    <>
      {serviceDescription.inviteCodeRequired === Some(true)
        ? <NativeView>
            <TextFieldUi.LabelText>
              {Lingui.trans(Lingui.msgTag`Invite code`)}
            </TextFieldUi.LabelText>
            <TextFieldUi.Root isInvalid={state.errorField === Some(#"invite-code")}>
              <TextFieldUi.Icon icon=SvgIconTicket.\"Ticket_Stroke2_Corner0_Rounded" />
              <SignupInfoUi.TextInput
                onChangeText={value => {
                  let trimmed = String.trim(value)
                  dispatch(SetInviteCode({value: trimmed}))
                  if state.errorField === Some(#"invite-code") && trimmed !== "" {
                    dispatch(ClearError({}))
                  }
                }}
                label={l(Lingui.msgTag`Required for this provider`)}
                value=state.inviteCode
                autoCapitalize=#none
                autoComplete=#email
                keyboardType=#"email-address"
                returnKeyType=#next
                submitBehavior={SignupInfoUi.native(#submit)}
                onSubmitEditing={SignupInfoUi.native(() => focusInput(emailInputRef))}
              />
            </TextFieldUi.Root>
          </NativeView>
        : React.null}
      <NativeView>
        <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`Email`)}</TextFieldUi.LabelText>
        <TextFieldUi.Root isInvalid={state.errorField === Some(#email)}>
          <TextFieldUi.Icon icon=SvgIconEnvelope.\"Envelope_Stroke2_Corner0_Rounded" />
          <SignupInfoUi.TextInput
            testID="emailInput"
            inputRef=emailInputRef
            onChangeText={value => {
              let trimmed = String.trim(value)
              dispatch(SetEmail({value: trimmed}))
              if hasWarnedEmail {
                setHasWarnedEmail(false)
              }
              if (
                state.errorField === Some(#email) &&
                trimmed !== "" &&
                EmailValidator.validate(trimmed)
              ) {
                dispatch(ClearError({}))
              }
            }}
            label={l(Lingui.msgTag`Enter your email address`)}
            value=state.email
            autoCapitalize=#none
            autoComplete=#email
            keyboardType=#"email-address"
            returnKeyType=#next
            submitBehavior={SignupInfoUi.native(#submit)}
            onSubmitEditing={SignupInfoUi.native(() => focusInput(passwordInputRef))}
          />
        </TextFieldUi.Root>
      </NativeView>
      <NativeView>
        <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`Password`)}</TextFieldUi.LabelText>
        <SignupInfoUi.PasswordField
          isInvalid={state.errorField === Some(#password)}
          testID="passwordInput"
          inputRef=passwordInputRef
          onChangeText={value => {
            dispatch(SetPassword({value: value}))
            if state.errorField === Some(#password) && String.length(value) >= 8 {
              dispatch(ClearError({}))
            }
          }}
          label={l(Lingui.msgTag`Choose your password`)}
          value=state.password
          autoComplete=#"new-password"
          returnKeyType=#next
          submitBehavior={SignupInfoUi.native(#blurAndSubmit)}
          onSubmitEditing={SignupInfoUi.native(() => focusBirthdate(birthdateInputRef))}
          passwordRules="minlength: 8;"
        />
      </NativeView>
      <NativeView>
        <SignupInfoUi.DateField.LabelText>
          {Lingui.trans(Lingui.msgTag`Your birth date`)}
        </SignupInfoUi.DateField.LabelText>
        <SignupInfoUi.DateField
          testID="date"
          inputRef=birthdateInputRef
          value={switch state.dateOfBirth {
          | Some(date) => SignupInfoUi.DateField.Date(date)
          | None => Text("")
          }}
          isInvalid={state.errorField === Some(#"date-of-birth")}
          onChangeDate={date => {
            dispatch(SetDateOfBirth({value: Some(sanitizeDate(Date.fromString(date)))}))
            if state.errorField === Some(#"date-of-birth") {
              dispatch(ClearError({}))
            }
          }}
          label={l(Lingui.msgTag`Date of birth`)}
          placeholder={l(Lingui.msgTag`Select your date of birth`)}
          accessibilityHint={l(Lingui.msgTag`Select your date of birth`)}
          maximumDate={Date.make()}
        />
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.gapSm])}>
        <Policies serviceDescription />
        {switch (isOverRegionMinAccessAge && isOverAppMinAccessAge, isOverMinAdultAge) {
        | (false, _) =>
          <SignupInfoUi.Admonition.Outer kind=#error>
            <SettingsAccountUi.Admonition.Row>
              <SettingsAccountUi.Admonition.Icon />
              <SettingsAccountUi.Admonition.Content>
                <SettingsAccountUi.Admonition.Text>
                  {Lingui.trans(
                    Lingui.msgTag`${Lingui.Text(
                      Lingui.pluralOtherText(
                        aaRegionConfig.minAccessAge,
                        {
                          other: "You must be # years of age or older to create an account in your region.",
                        },
                      ),
                    )}`,
                  )}
                </SettingsAccountUi.Admonition.Text>
                {AppEnv.isNative && !isDeviceGeolocationGranted && isOverAppMinAccessAge
                  ? <SettingsAccountUi.Admonition.Text>
                      {
                        let label = l(Lingui.msgTag`Tap here to update your location with GPS.`)
                        let {to, onPress} = RescriptUi.createStaticClick(() =>
                          BadgeUi.openDialog(locationControl)
                        )
                        Lingui.transWithComponents(
                          Lingui.msgTag`Have we got your location wrong? <0>Tap here to update your location with GPS.</0>`,
                          dict{"0": <RescriptUi.SimpleStaticLinkSlot label to onPress />},
                        )
                      }
                    </SettingsAccountUi.Admonition.Text>
                  : React.null}
              </SettingsAccountUi.Admonition.Content>
            </SettingsAccountUi.Admonition.Row>
          </SignupInfoUi.Admonition.Outer>
        | (true, false) =>
          <SignupInfoUi.Admonition kind=#warning>
            {Lingui.trans(
              Lingui.msgTag`If you are not yet an adult according to the laws of your country, your parent or legal guardian must read these Terms on your behalf.`,
            )}
          </SignupInfoUi.Admonition>
        | _ => React.null
        }}
      </NativeView>
      {AppEnv.isNative
        ? <DeviceLocationRequestDialog
            control=locationControl
            onLocationAcquired={({geolocation, closeDialog}) =>
              closeDialog(() => {
                setDeviceGeolocation(Some(geolocation))
                RescriptUi.Toast.showText(
                  l(Lingui.msgTag`Your location has been updated.`),
                  {kind: #success},
                )
              })}
          />
        : React.null}
    </>
  }
  <>
    <NativeView style={Style.Array([RescriptUi.gapMd, RescriptUi.ptLg])}>
      {state.error !== ""
        ? <SignupInfoUi.Admonition kind=#error>{React.string(state.error)}</SignupInfoUi.Admonition>
        : React.null}
      <SignupInfoUi.HostingProvider
        minimal=true
        serviceUrl=state.serviceUrl
        onSelectServiceUrl={value => dispatch(SetServiceUrl({value: value}))}
      />
      {content}
    </NativeView>
    <BackNextButtons
      hideNext={!isOverRegionMinAccessAge}
      showRetry=isServerError
      isLoading=state.isLoading
      onBackPress=onPressBack
      onNextPress
      onRetryPress=refetchServer
      overrideNextText=?{hasWarnedEmail ? Some(l(Lingui.msgTag`It's correct`)) : None}
    />
  </>
}

let \"StepInfo" = make
