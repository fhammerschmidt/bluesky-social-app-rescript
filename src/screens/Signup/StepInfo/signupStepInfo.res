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
  ref.React.current->Nullable.toOption->Option.forEach(handle => handle.DateFieldTypes.focus())

type contentState = Loading | MissingServiceDescription | Ready(SignupState.serviceDescription)

let contentState = (state: SignupState.state, starterPackLoading) =>
  if state.isLoading || starterPackLoading {
    Loading
  } else {
    switch state.serviceDescription {
    | None => MissingServiceDescription
    | Some(description) => Ready(description)
    }
  }

type appMinimum = MeetsAppMinimum | BelowAppMinimum
type agePolicy = NoBirthdate | RegionBlocked(appMinimum) | AppBlocked | Minor | Adult

let agePolicy = (date, regionMinimum) => {
  let meetsRegion = overAge(date, regionMinimum)
  let meetsApp = overAge(date, AgeAssuranceConstants.minAccessAge)
  let isAdult = overAge(date, 18.0)
  switch date {
  | None => NoBirthdate
  | Some(_) if !meetsRegion => RegionBlocked(meetsApp ? MeetsAppMinimum : BelowAppMinimum)
  | Some(_) if !meetsApp => AppBlocked
  | Some(_) => isAdult ? Adult : Minor
  }
}

let isRegionBlocked = policy =>
  switch policy {
  | RegionBlocked(_) => true
  | _ => false
  }

let canCorrectRegion = policy =>
  switch policy {
  | RegionBlocked(MeetsAppMinimum) => true
  | _ => false
  }

type fieldProblem =
  | MissingInviteCode
  | MissingEmail
  | InvalidEmail
  | MissingPassword
  | ShortPassword
  | MissingBirthdate

let validateIdentity = (state: SignupState.state) => {
  let requiresInvite =
    state.serviceDescription
    ->Option.map(info => info.inviteCodeRequired === Some(true))
    ->Option.getOr(false)
  switch (requiresInvite, state.inviteCode, state.email) {
  | (true, "", _) => Error(MissingInviteCode)
  | (_, _, "") => Error(MissingEmail)
  | (_, _, email) if !EmailValidator.validate(email) => Error(InvalidEmail)
  | _ => Ok()
  }
}

let validatePasswordAndBirthdate = (state: SignupState.state) =>
  switch state.password {
  | "" => Error(MissingPassword)
  | password if String.length(password) < 8 => Error(ShortPassword)
  | _ => state.dateOfBirth->Option.isNone ? Error(MissingBirthdate) : Ok()
  }

let fieldError = (l, problem): SignupState.action =>
  switch problem {
  | MissingInviteCode =>
    SetError({
      value: l(Lingui.msg({message: "Please enter your invite code."})),
      field: #"invite-code",
    })
  | MissingEmail =>
    SetError({value: l(Lingui.msg({message: "Please enter your email."})), field: #email})
  | InvalidEmail =>
    SetError({value: l(Lingui.msg({message: "Your email appears to be invalid."})), field: #email})
  | MissingPassword =>
    SetError({value: l(Lingui.msg({message: "Please choose your password."})), field: #password})
  | ShortPassword =>
    SetError({
      value: l(Lingui.msg({message: "Your password must be at least 8 characters long."})),
      field: #password,
    })
  | MissingBirthdate =>
    SetError({
      value: l(Lingui.msg({message: "Please enter your date of birth."})),
      field: #"date-of-birth",
    })
  }

type emailWarning = [#Unwarned | #ConfirmationRequested]
type emailCheck = ConfirmChangedAddress | ContinueValidation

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
  let preemptivelyCompleteActivePolicyUpdate = UsePolicyUpdateState.usePreemptivelyCompleteActivePolicyUpdate()
  let prevEmailValueRef = React.useRef(state.email)
  let emailInputRef = React.useRef(Nullable.null)
  let passwordInputRef = React.useRef(Nullable.null)
  let birthdateInputRef = React.useRef(Nullable.null)
  let aaRegionConfig = AgeAssuranceUtil.useAgeAssuranceRegionConfigWithFallback()
  let {setDeviceGeolocation} = GeolocationProvider.useDeviceGeolocationApi()
  let locationControl = BadgeUi.useDialogControl()
  let agePolicy = agePolicy(state.dateOfBirth, aaRegionConfig.minAccessAge)
  let isDeviceGeolocationGranted = GeolocationProvider.useIsDeviceGeolocationGranted()
  let (emailWarning, setEmailWarning) = ReactState.useVariantState((#Unwarned: emailWarning))
  let tldtsRef = React.useRef(None)
  React.useEffect0(() => {
    loadTLDs()->Promise.thenResolve(tldts => tldtsRef.current = Some(tldts))->ignore
    preloadViewShot()->ignore
    None
  })
  let onNextPress = () => {
    let email = state.email
    let emailChanged = prevEmailValueRef.current !== email
    switch agePolicy {
    | RegionBlocked(_) => ()
    | _ =>
      switch validateIdentity(state) {
      | Error(problem) => dispatch(fieldError(l, problem))
      | Ok() =>
        let check = switch (emailChanged, tldtsRef.current) {
        | (true, Some(tldts)) =>
          Email.isEmailMaybeInvalid(email, tldts) ? ConfirmChangedAddress : ContinueValidation
        | _ =>
          if emailWarning === #ConfirmationRequested {
            setEmailWarning(#Unwarned)
          }
          ContinueValidation
        }
        prevEmailValueRef.current = email
        switch check {
        | ConfirmChangedAddress =>
          setEmailWarning(#ConfirmationRequested)
          dispatch(
            SetError({
              value: l(
                Lingui.msg({
                  message: "Please double-check that you have entered your email address correctly.",
                }),
              ),
            }),
          )
        | ContinueValidation =>
          switch validatePasswordAndBirthdate(state) {
          | Error(problem) => dispatch(fieldError(l, problem))
          | Ok() =>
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
  }
  let content = switch contentState(state, isLoadingStarterPack) {
  | Loading =>
    <NativeView style={Style.Array([RescriptUi.alignCenter])}>
      <SignupInfoUi.Loader size=#xl />
    </NativeView>
  | MissingServiceDescription => React.null
  | Ready(serviceDescription) =>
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
              if emailWarning === #ConfirmationRequested {
                setEmailWarning(#Unwarned)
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
        <PasswordField
          isInvalid={state.errorField === Some(#password)}
          testID="passwordInput"
          inputRef={ReactRef.Object(passwordInputRef)}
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
          submitBehavior=?{SignupInfoUi.native(#blurAndSubmit)}
          onSubmitEditing=?{SignupInfoUi.native(_ => focusBirthdate(birthdateInputRef))}
          passwordRules="minlength: 8;"
        />
      </NativeView>
      <NativeView>
        <TextFieldUi.LabelText>
          {Lingui.trans(Lingui.msgTag`Your birth date`)}
        </TextFieldUi.LabelText>
        <DateField
          testID="date"
          inputRef={ReactRef.Object(birthdateInputRef)}
          value={switch state.dateOfBirth {
          | Some(date) => JsDate.Date(date)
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
          maximumDate={JsDate.Date(Date.make())}
        />
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.gapSm])}>
        <Policies serviceDescription />
        {switch agePolicy {
        | RegionBlocked(_) | AppBlocked =>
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
                {AppEnv.isNative && !isDeviceGeolocationGranted && canCorrectRegion(agePolicy)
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
        | Minor =>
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
      <HostingProvider
        minimal=true
        serviceUrl=state.serviceUrl
        onSelectServiceUrl={value => dispatch(SetServiceUrl({value: value}))}
      />
      {content}
    </NativeView>
    <BackNextButtons
      hideNext={isRegionBlocked(agePolicy)}
      showRetry=isServerError
      isLoading=state.isLoading
      onBackPress=onPressBack
      onNextPress
      onRetryPress=refetchServer
      overrideNextText=?{emailWarning === #ConfirmationRequested
        ? Some(l(Lingui.msgTag`It's correct`))
        : None}
    />
  </>
}

let \"StepInfo" = make
