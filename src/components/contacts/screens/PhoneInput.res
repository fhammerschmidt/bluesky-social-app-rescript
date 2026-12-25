module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

module ErrorText = {
  type props = {children: React.element}

  let make = React.component(({children}: props) => {
    let t = RescriptUi.useTheme()
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textMd,
        Style.Object(dict{"color": Bindings.JsValue.toUnknown(RescriptUi.negative500(t.palette))}),
        RescriptUi.leadingSnug,
        RescriptUi.mtMd,
      ])}
    >
      {children}
    </RescriptUi.Text>
  })
}

module LegalDisclaimer = {
  type props = {}

  let make = React.component((_props: props) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let style = Style.Array([
      RescriptUi.textXs,
      Style.Object(t.atoms.text_contrast_medium),
      RescriptUi.leadingSnug,
    ])
    <Bindings.NativeView style={Style.Array([RescriptUi.gapXs])}>
      <RescriptUi.Text style={Style.Array([style, RescriptUi.fontMedium])}>
        {Lingui.trans(Lingui.msgTag`How we use your number:`)}
      </RescriptUi.Text>
      <RescriptUi.Text style>
        {React.string("•")}
        {React.string(" ")}
        {Lingui.trans(Lingui.msgTag`Sent to our phone number verification provider Plivo`)}
      </RescriptUi.Text>
      <RescriptUi.Text style>
        {React.string("• ")}
        {Lingui.trans(Lingui.msgTag`Deleted by Plivo after verification`)}
      </RescriptUi.Text>
      <RescriptUi.Text style>
        {React.string("•")}
        {React.string(" ")}
        {Lingui.trans(Lingui.msgTag`Held by Bluesky for 7 days to prevent abuse, then deleted`)}
      </RescriptUi.Text>
      <RescriptUi.Text style>
        {React.string("•")}
        {React.string(" ")}
        {Lingui.trans(Lingui.msgTag`Stored as part of a secure code for matching with others`)}
      </RescriptUi.Text>
      <RescriptUi.Text style={Style.Array([style, RescriptUi.mtXs])}>
        {Lingui.transWithComponents(
          Lingui.msg({
            message: "By continuing, you consent to this use. You may change your mind any time by visiting settings. <0>Learn more</0>",
          }),
          dict{
            "0": <RescriptUi.InlineLinkText
              to=ContactVerificationUi.privacyPolicy
              label={l(
                Lingui.msg({
                  message: "Learn more about importing contacts",
                  context: "english-only-resource",
                }),
              )}
              style={Style.Array([RescriptUi.textXs, RescriptUi.leadingSnug])}
            >
              {Lingui.trans(Lingui.msg({message: "Learn more", context: "english-only-resource"}))}
            </RescriptUi.InlineLinkText>,
          },
        )}
      </RescriptUi.Text>
    </Bindings.NativeView>
  })
}

let isFeatureEnabled = (code: InternationalTelephoneCodes.countryCode) =>
  CountryAllowlist.isFindContactsFeatureEnabled(Nullable.make(code :> string))

type props = ContactDiscoveryUi.SkipScreen.props

let \"PhoneInput" = React.component(({state, dispatch, context, onSkip}: props) => {
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let t = RescriptUi.useTheme()
  let client = ListQueryContext.useAppviewClient()
  let location = CountryAllowlist.useGeolocation()
  let (countryCode, setCountryCode) = Bindings.ReactState.useLazyVariantState(() =>
    switch ContactsFlowState.phoneCountryCode(state) {
    | Some(code) => code
    | None => InternationalTelephoneCodes.getDefaultCountry(Nullable.make(location))
    }
  )
  let (phoneNumber, setPhoneNumber) = Bindings.ReactState.useStringState(
    ContactsFlowState.phoneNumber(state)->Option.getOr(""),
  )
  let gutters = ContactVerificationUi.useGutters((0., #wide))
  let insets = Bindings.NativeSafeArea.useInsets()
  let (error, setError) = Bindings.ReactState.useStringState("")
  let (formatError, setFormatError) = Bindings.ReactState.useStringState("")

  let {mutate: submit, isPending} = Bindings.ReactQuery.useLifecycleMutation({
    mutationFn: async ({phoneCountryCode, phoneNumber}: ContactsFlowState.phoneInput) => {
      let _ = await RescriptAtproto.Client.call(
        client,
        ContactVerificationUi.startPhoneVerification,
        {phone: PhoneNumber.constructFullPhoneNumber(phoneCountryCode, phoneNumber)},
      )
    },
    onSuccess: (_, {phoneCountryCode, phoneNumber}) => {
      dispatch(ContactsFlowState.Submit({payload: {phoneCountryCode, phoneNumber}}))
      PostUi.metric(
        ax,
        "contacts:phone:phoneEntered",
        dict{"entryPoint": Bindings.JsValue.toUnknown(context)},
      )
    },
    onMutate: () => {
      Bindings.NativeApi.Keyboard.dismiss()
      setError("")
      setFormatError("")
    },
    onError: reason =>
      if AccountSecurityUi.isNetworkError(reason) {
        setError(l(Lingui.msgTag`A network error occurred. Please check your internet connection`))
      } else {
        switch AccountSecurityUi.matchError(reason, ContactVerificationUi.startPhoneVerification) {
        | Some("RateLimitExceeded") =>
          setError(l(Lingui.msgTag`Rate limit exceeded. Please try again later.`))
        | Some("InvalidPhone") =>
          setError(
            l(
              Lingui.msgTag`The verification provider was unable to send a code to your phone number. Please check your phone number and try again.`,
            ),
          )
        | _ =>
          AccountSecurityUi.logError("Verify phone number failed", {safeMessage: reason})
          setError(
            l(
              Lingui.msgTag`An error occurred. ${Lingui.Text(
                SettingsUtilityUi.cleanError(Bindings.JsValue.toUnknown(reason)),
              )}`,
            ),
          )
        }
      },
  })
  let enabled = isFeatureEnabled(countryCode)
  let onSubmitNumber = () =>
    if enabled && phoneNumber != "" {
      switch PhoneNumber.processPhoneNumber(phoneNumber, countryCode) {
      | Valid({formatted, countryCode}) =>
        setPhoneNumber(formatted)
        setCountryCode(countryCode)
        if isFeatureEnabled(countryCode) {
          submit({phoneCountryCode: countryCode, phoneNumber: formatted})
        }
      | Invalid({?reason}) =>
        setFormatError(
          switch reason {
          | Some(reason) => reason
          | None => l(Lingui.msgTag`Invalid phone number`)
          },
        )
      }
    }
  let paddingBottom = Math.max(insets.bottom, RescriptUi.spaceXl)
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
      keyboardShouldPersistTaps=#handled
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
        {Lingui.trans(
          Lingui.msgTag`We need to verify your number before we can look for your friends. A verification code will be sent to this number.`,
        )}
      </RescriptUi.Text>
      <Bindings.NativeView style={Style.Array([RescriptUi.mt2xl])}>
        <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`Phone number`)}</TextFieldUi.LabelText>
        <Bindings.NativeView
          style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm, RescriptUi.alignCenter])}
        >
          <Bindings.NativeView>
            <InternationalPhoneCodeSelect
              value={Some(countryCode)} onChange={value => setCountryCode(value)}
            />
          </Bindings.NativeView>
          <Bindings.NativeView style={Style.Array([RescriptUi.flex1])}>
            <TextFieldUi.Root isInvalid={formatError != "" || !enabled}>
              <TextFieldUi.PhoneNumberInput
                label={l(Lingui.msgTag`Phone number`)}
                value=phoneNumber
                onChangeText={text => {
                  if formatError != "" {
                    setFormatError("")
                  }
                  let pasted = if (
                    Math.abs((String.length(text) - String.length(phoneNumber))->Int.toFloat) > 1.
                  ) {
                    PhoneNumber.getCountryCodeFromPastedNumber(text)
                  } else {
                    None
                  }
                  switch pasted {
                  | Some({countryCode, rest}) =>
                    setCountryCode(countryCode)
                    setPhoneNumber(rest)
                  | None => setPhoneNumber(text)
                  }
                }}
                placeholder=Null.null
                keyboardType={ContactVerificationUi.phoneKeyboard({
                  ios: #"number-pad",
                  android: #"phone-pad",
                })}
                autoComplete=#tel
                returnKeyType={ContactVerificationUi.androidReturnKey(#next)}
                onSubmitEditing=onSubmitNumber
              />
            </TextFieldUi.Root>
          </Bindings.NativeView>
        </Bindings.NativeView>
      </Bindings.NativeView>
      {!enabled
        ? <ErrorText>
            {Lingui.trans(
              Lingui.msgTag`Support for this feature in your country has not been enabled yet! Please check back later.`,
            )}
          </ErrorText>
        : Bindings.ReactElements.falseNode}
      {error != "" ? <ErrorText>{React.string(error)}</ErrorText> : React.string(error)}
      {formatError != ""
        ? <ErrorText>{React.string(formatError)}</ErrorText>
        : React.string(formatError)}
      <Bindings.NativeView style={Style.Array([RescriptUi.mtAuto, RescriptUi.pyXl])}>
        <LegalDisclaimer />
      </Bindings.NativeView>
    </ContactVerificationUi.Content>
    <Bindings.NativeKeyboardController.PaddingView
      behavior=#padding keyboardVerticalOffset={insets.top - paddingBottom + RescriptUi.spaceXl}
    >
      <Bindings.NativeView
        style={Style.Array([
          gutters,
          Style.Object(dict{"paddingBottom": Bindings.JsValue.toUnknown(paddingBottom)}),
        ])}
      >
        <FindContactsSettingsUi.Button
          disabled={phoneNumber == "" || isPending}
          label={l(Lingui.msgTag`Send code`)}
          size=#large
          color=#primary
          onPress=onSubmitNumber
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Send code`)}</BadgeUi.ButtonText>
          {isPending
            ? <BadgeUi.SizedButtonIcon icon=SettingsUtilityUi.loaderIcon />
            : Bindings.ReactElements.falseNode}
        </FindContactsSettingsUi.Button>
      </Bindings.NativeView>
    </Bindings.NativeKeyboardController.PaddingView>
  </Bindings.NativeView>
})

let make = \"PhoneInput"
