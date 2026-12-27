module Style = NativeStyle

let useDialogControl = BadgeUi.useDialogControl

type props = {control: BadgeUi.dialogControl}

// Best-effort mapping of the app language to a KWS-supported language.
let convertToKWSSupportedLanguage = appLanguage =>
  switch appLanguage {
  | "en-GB" => Some("en")
  | "pt-PT" => Some("pt")
  | "zh-Hans-CN" => Some("zh-Hans")
  | "zh-Hant-HK" | "zh-Hant-TW" => Some("zh-Hant")
  | _ =>
    AgeAssuranceDialogConstants.\"KWS_SUPPORTED_LANGS"
    ->Array.find(item => item.value === appLanguage)
    ->Option.map(item => item.value)
  }

type emailValidation = Valid | Maybe | Invalid

module Inner = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let {currentAccount} = SettingsAccountUi.useSession()
    let {appLanguage} = TranslationUi.useLanguagePrefs()
    let cleanError = UseCleanError.useCleanError()
    let dialog = BadgeUi.useDialogContext()
    let {state: {?lastInitiatedAt}} = AgeAssuranceUi.useAgeAssurance()
    let getTimeAgo = UseTimeAgo.useGetTimeAgo(None)
    let tlds = AgeAssuranceDialogUi.useTlds()
    let createSupportLink = AgeAssuranceDialogUi.useCreateSupportLink()
    let recentlyInitiated =
      lastInitiatedAt->Option.filter(value =>
        value !== "" && Date.getTime(Date.fromString(value)) > Date.now() - 300000.0
      )
    let (phase, setPhase) = ReactState.useVariantState(#form)
    let initialEmail = switch currentAccount {
    | Nullable.Value(account) => account.email->Nullable.toOption->Option.getOr("")
    | _ => ""
    }
    let (email, setEmail) = ReactState.useStringState(initialEmail)
    let (emailError, setEmailError) = ReactState.useStringState("")
    let (languageError, setLanguageError) = ReactState.useBoolState(false)
    let (disabled, setDisabled) = ReactState.useBoolState(false)
    let (language, setLanguage) = React.useState(() => convertToKWSSupportedLanguage(appLanguage))
    let (error, setError) = React.useState(() => React.null)
    let {mutateAsync: begin, isPending} = UseBeginAgeAssurance.useBeginAgeAssurance()

    let runEmailValidation = () =>
      if EmailValidator.validate(email) {
        setEmailError("")
        setDisabled(false)
        switch tlds {
        | Some(tlds) if Email.isEmailMaybeInvalid(email, tlds) =>
          setEmailError(
            translate(
              Lingui.msgTag`Please double-check that you have entered your email address correctly.`,
            ),
          )
          Maybe
        | _ => Valid
        }
      } else {
        setEmailError(translate(Lingui.msgTag`Please enter a valid email address.`))
        setDisabled(true)
        Invalid
      }

    let onError = reason => {
      let fallback = React.string(translate(Lingui.msgTag`Something went wrong, please try again`))
      let message = switch AgeAssuranceDialogUi.ErrorView.fromRaw(reason) {
      | Xrpc(_) =>
        switch AgeAssuranceApiUi.matchXrpcError(reason, AgeAssuranceApiUi.begin) {
        | Some("InvalidEmail") =>
          let text = React.string(
            translate(
              Lingui.msgTag`Please enter a valid, non-temporary email address. You may need to access this email in the future.`,
            ),
          )
          AgeAssuranceApiUi.metricError(
            analytics,
            "ageAssurance:initDialogError",
            {code: "InvalidEmail"},
          )->ignore
          text
        | Some("DidTooLong") =>
          let message =
            <>
              {Lingui.transWithComponents(
                Lingui.msgTag`We're having issues initializing the age assurance process for your account. Please <0>contact support</0> for assistance.`,
                dict{
                  "0": <AgeAssuranceDialogUi.SimpleLinkSlot
                    to={createSupportLink({code: #AA_DID, email})}
                    label={translate(Lingui.msgTag`Contact support`)}
                  />,
                },
              )}
            </>
          AgeAssuranceApiUi.metricError(
            analytics,
            "ageAssurance:initDialogError",
            {code: "DidTooLong"},
          )->ignore
          message
        | _ =>
          AgeAssuranceApiUi.metricError(
            analytics,
            "ageAssurance:initDialogError",
            {code: "other"},
          )->ignore
          fallback
        }
      | _ =>
        let {clean, raw} = cleanError(reason)
        let message = switch (clean, raw) {
        | (Some(clean), _) if clean !== "" => React.string(clean)
        | (_, Some(raw)) if raw !== "" => React.string(raw)
        | _ => fallback
        }
        AgeAssuranceApiUi.metricError(
          analytics,
          "ageAssurance:initDialogError",
          {code: "other"},
        )->ignore
        message
      }
      setError(_ => message)
    }

    // Only the chosen mutation is awaited. An invalid form returns immediately;
    // a thrown validation error still reaches the original raw-reason handler.
    let onSubmit = NativeControl.createSelectedAwaitGuard(() => {
      setLanguageError(false)
      PostUi.metricRaw(analytics, "ageAssurance:initDialogSubmit", dict{})->ignore
      NativeControl.tryCatchSync(
        () =>
          switch runEmailValidation() {
          | Invalid => None
          | Valid | Maybe =>
            switch language {
            | Some(language) if language !== "" =>
              Some(
                (
                  {
                    start: () => begin({email, language}),
                    onSuccess: () => setPhase(#success),
                    onFailure: onError,
                  }: NativeControl.awaitSelection<unit>
                ),
              )
            | _ =>
              setLanguageError(true)
              None
            }
          },
        reason => {
          onError(reason)
          None
        },
      )
    })

    <NativeView>
      <NativeView style={Style.Array([RescriptUi.alignStart])}>
        <AgeAssuranceBadge />
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textXl,
            RescriptUi.fontBold,
            RescriptUi.ptXl,
            RescriptUi.pbMd,
          ])}
        >
          {switch phase {
          | #success => Lingui.trans(Lingui.msgTag`Success!`)
          | #form => Lingui.trans(Lingui.msgTag`Verify your age`)
          }}
        </RescriptUi.Text>
        <NativeView style={Style.Array([RescriptUi.pbXl, RescriptUi.gapSm])}>
          {switch phase {
          | #success =>
            <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}>
              {Lingui.trans(
                Lingui.msgTag`Please check your email inbox for further instructions. It may take a minute or two to arrive.`,
              )}
            </RescriptUi.Text>
          | #form =>
            <>
              <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}>
                {Lingui.transWithComponents(
                  Lingui.msgTag`We have partnered with <0>KWS</0> to handle age verification. When you click "Begin" below, KWS will email you instructions to complete the verification process. If your email address has already been used to verify your age for another game or service that uses KWS, you won’t need to do it again. When you’re done, you'll be brought back to continue using Bluesky.`,
                  dict{
                    "0": <AgeAssuranceDialogUi.SimpleLinkSlot
                      label={translate(Lingui.msgTag`KWS website`)}
                      to=AgeAssuranceDialogConstants.urls.kwsHome
                      style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}
                    />,
                  },
                )}
              </RescriptUi.Text>
              <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}>
                {Lingui.trans(Lingui.msgTag`This should only take a few minutes.`)}
              </RescriptUi.Text>
            </>
          }}
        </NativeView>
        {switch phase {
        | #success =>
          <NativeView style={Style.Array([RescriptUi.wFull])}>
            <AgeAssuranceDialogUi.Button
              label={translate(Lingui.msgTag`Close dialog`)}
              size=#large
              variant=#solid
              color=#secondary
              onPress={() => BadgeUi.close(dialog)}
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Close dialog`)}</BadgeUi.ButtonText>
            </AgeAssuranceDialogUi.Button>
          </NativeView>
        | #form =>
          <>
            <Divider />
            <NativeView
              style={Style.Array([
                RescriptUi.wFull,
                RescriptUi.ptXl,
                RescriptUi.gapLg,
                RescriptUi.pbLg,
              ])}
            >
              {switch recentlyInitiated {
              | Some(value) =>
                <AgeAssuranceDialogUi.Admonition kind=#warning>
                  {Lingui.trans(
                    Lingui.msgTag`You initiated this flow already, ${Lingui.Text(
                      getTimeAgo(
                        Text(value),
                        Date(Date.make()),
                        Nullable.make({UseTimeAgo.format: #long}),
                      ),
                    )} ago. It may take up to 5 minutes for emails to reach your inbox. Please consider waiting a few minutes before trying again.`,
                  )}
                </AgeAssuranceDialogUi.Admonition>
              | None => React.null
              }}
              <NativeView>
                <TextFieldUi.LabelText>
                  {Lingui.trans(Lingui.msgTag`Your email`)}
                </TextFieldUi.LabelText>
                <TextFieldUi.Root isInvalid={emailError !== ""}>
                  <AgeAssuranceDialogUi.EmailInput
                    label={translate(Lingui.msgTag`Your email`)}
                    placeholder={translate(Lingui.msgTag`Your email`)}
                    value=email
                    onChangeText=setEmail
                    onFocus={() => setEmailError("")}
                    onBlur={() => runEmailValidation()->ignore}
                    returnKeyType=#done
                    autoCapitalize=#none
                    autoComplete=#off
                    autoCorrect=false
                    onSubmitEditing=onSubmit
                  />
                </TextFieldUi.Root>
                {emailError !== ""
                  ? <AgeAssuranceDialogUi.Admonition
                      kind=#error style={Style.Array([RescriptUi.mtSm])}
                    >
                      {React.string(emailError)}
                    </AgeAssuranceDialogUi.Admonition>
                  : <AgeAssuranceDialogUi.Admonition
                      kind=#tip style={Style.Array([RescriptUi.mtSm])}
                    >
                      {Lingui.trans(
                        Lingui.msgTag`Use your account email address, or another real email address you control, in case KWS or Bluesky needs to contact you.`,
                      )}
                    </AgeAssuranceDialogUi.Admonition>}
              </NativeView>
              <NativeView>
                <TextFieldUi.LabelText>
                  {Lingui.trans(Lingui.msgTag`Your preferred language`)}
                </TextFieldUi.LabelText>
                <AgeAssuranceDialogUi.LanguageSelect
                  label={translate(Lingui.msgTag`Preferred language`)}
                  value=?language
                  onChange={value => {
                    setLanguage(_ => Some(value))
                    setLanguageError(false)
                  }}
                  items=AgeAssuranceDialogConstants.\"KWS_SUPPORTED_LANGS"
                  disabledBlueskySupportedLanguageSanitization=true
                />
                {languageError
                  ? <AgeAssuranceDialogUi.Admonition
                      kind=#error style={Style.Array([RescriptUi.mtSm])}
                    >
                      {Lingui.trans(Lingui.msgTag`Please select a language`)}
                    </AgeAssuranceDialogUi.Admonition>
                  : React.null}
              </NativeView>
              {JsValue.isTruthy(error)
                ? <AgeAssuranceDialogUi.Admonition kind=#error>
                    {error}
                  </AgeAssuranceDialogUi.Admonition>
                : React.null}
              <AgeAssuranceDialogUi.Button
                disabled
                label={translate(Lingui.msgTag`Begin age assurance process`)}
                size=#large
                variant=#solid
                color=#primary
                onPress=onSubmit
              >
                <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Begin`)}</BadgeUi.ButtonText>
                <AgeAssuranceUi.ButtonIcon
                  icon={isPending
                    ? AccountDataDialogsUi.loaderIcon
                    : SvgIconShield.\"ShieldCheck_Stroke2_Corner0_Rounded"}
                  position=#right
                />
              </AgeAssuranceDialogUi.Button>
            </NativeView>
          </>
        }}
      </NativeView>
    </NativeView>
  }
}

@react.componentWithProps
let make = ({control}: props) => {
  let {translate} = Lingui.useLingui()
  <AgeAssuranceDialogUi.Outer control>
    <ModerationDialogUi.Handle />
    <ModerationDialogUi.ScrollableInner
      label={translate(
        Lingui.msgTag`Begin the age assurance process by completing the fields below.`,
      )}
      style={Style.Array([RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400)}))])}
    >
      <Inner />
      <ModerationDialogUi.Close />
    </ModerationDialogUi.ScrollableInner>
  </AgeAssuranceDialogUi.Outer>
}

let \"AgeAssuranceInitDialog" = make
