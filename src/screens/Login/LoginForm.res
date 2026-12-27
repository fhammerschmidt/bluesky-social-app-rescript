module Style = NativeStyle

type props = {
  error: string,
  serviceUrl: string,
  serviceDescription: option<RescriptAtproto.Server.describeServer>,
  initialHandle: string,
  setError: string => unit,
  setServiceUrl: string => unit,
  onPressRetryConnect: unit => unit,
  onPressBack: unit => unit,
  onPressForgotPassword: unit => unit,
  onAttemptSuccess: unit => unit,
  onAttemptFailed: unit => unit,
  onPressCreateAccount: unit => unit,
}

type pendingLogin = {service: string, fullIdent: string, passwordLength: int}
type errorField = [#none | #identifier | #password | #twoFactor]

module HostingProviderIndicator = {
  type props = {state: PdsDetection.state, onPress: unit => unit}

  @react.componentWithProps
  let make = ({state, onPress}: props) => {
    let theme = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let {gtMobile} = RescriptUi.useBreakpoints()
    <LoginFormUi.Button
      testID="selectServiceButton"
      label={l(Lingui.msgTag`Change hosting provider`)}
      accessibilityHint={l(
        Lingui.msgTag`Opens a dialog to change the hosting provider you sign in to`,
      )}
      style={Style.Array([
        gtMobile
          ? Style.False
          : Style.Array([RescriptUi.mtAuto, RescriptUi.mbSm, RescriptUi.selfCenter]),
      ])}
      size=#small
      color=#secondary
      variant=#ghost
      onPress
    >
      <LoginFormUi.ButtonText
        style={Style.Array([Style.Object(theme.atoms.text_contrast_medium), RescriptUi.fontNormal])}
        numberOfLines=1.
      >
        {switch state {
        | PdsDetection.Detected({pdsUrl}) | Overridden({pdsUrl}) =>
          Lingui.trans(
            Lingui.msgTag`Hosting provider: ${Lingui.Text(UrlHelpers.toNiceHostingUrl(pdsUrl))}`,
          )
        | Email({}) => Lingui.trans(Lingui.msgTag`Hosting provider: Bluesky`)
        | _ => Lingui.trans(Lingui.msgTag`Hosting provider`)
        }}
      </LoginFormUi.ButtonText>
      {React.jsx(
        SvgIconChevron.\"TinyChevronBottom_Stroke2_Corner0_Rounded",
        dict{
          "width": JsValue.toUnknown(8.),
          "style": JsValue.toUnknown(Style.Array([Style.Object(theme.atoms.text_contrast_medium)])),
        },
      )}
    </LoginFormUi.Button>
  }
}

let focusInput = ref => ref.React.current->Nullable.toOption->Option.forEach(NativeTextInput.focus)

@react.componentWithProps
let make = (
  {
    error,
    serviceUrl,
    serviceDescription,
    initialHandle,
    setError,
    setServiceUrl,
    onPressRetryConnect,
    onPressBack,
    onPressForgotPassword,
    onAttemptSuccess,
    onAttemptFailed,
    onPressCreateAccount,
  }: props,
) => {
  let theme = RescriptUi.useTheme()
  let (phase, setPhase) = ReactState.useVariantState(#idle)
  let processing = phase == #processing
  let (errorField, setErrorField) = ReactState.useVariantState((#none: errorField))
  let (authFactorTokenNeeded, setAuthFactorTokenNeeded) = ReactState.useBoolState(false)
  let (showResolveError, setShowResolveError) = ReactState.useBoolState(false)
  let (identifier, setIdentifier) = ReactState.useStringState(initialHandle)
  let (password, setPassword) = ReactState.useStringState("")
  let (identifierFocused, setIdentifierFocused) = ReactState.useBoolState(false)
  let (authFactorToken, setAuthFactorToken) = ReactState.useStringState("")
  let identifierRef: NativeTextInput.inputRef = React.useRef(Nullable.null)
  let passwordRef: NativeTextInput.inputRef = React.useRef(Nullable.null)
  let hasFocusedOnce = React.useRef(false)
  let {translate: l} = Lingui.useLingui()
  let {login} = LoginFormUi.useSessionApi()
  let accounts = BadgeUi.useSession()->BadgeUi.accounts
  let requestNotificationsPermission = NotificationPermissionUi.useRequestNotificationsPermission()
  let {setShowLoggedOut} = HomeScreenUi.useLoggedOutViewControls()
  let setHasCheckedForStarterPack = UsedStarterPacks.useSetHasCheckedForStarterPack()
  let serverInputControl = BadgeUi.useDialogControl()
  let confirmHostingProviderControl = BadgeUi.useDialogControl()
  let (pendingLogin, setPendingLogin) = ReactState.useOptionalDataState(
    (None: option<pendingLogin>),
  )
  let hostingProvider = PdsDetection.useHostingProvider({identifier, defaultService: serviceUrl})
  let {gtMobile} = RescriptUi.useBreakpoints()
  let showUnresolvedError = switch hostingProvider.state {
  | Unresolved({}) => !identifierFocused
  | _ => false
  }

  // The actual login is attempted only after provider selection/confirmation.
  // Read current form state, and leave the submitting phase active on success.
  let attemptLogin = NativeControl.createSelectedAwaitGuard(((service, fullIdent)) => {
    setPhase(#processing)
    Some(
      (
        {
          start: () =>
            login(
              {
                service,
                identifier: fullIdent,
                password,
                authFactorToken: switch Password.checkAndFormatResetCode(authFactorToken) {
                | Valid(code) => code
                | Invalid => authFactorToken->String.trim
                },
              },
              #LoginForm,
            ),
          onSuccess: () => {
            onAttemptSuccess()
            setShowLoggedOut(false)
            setHasCheckedForStarterPack(true)
            requestNotificationsPermission(#Login)->ignore
          },
          onFailure: reason => {
            let errMsg = JsPromise.stringify(reason)
            setPhase(#idle)
            if RescriptAtproto.PasswordSession.isAuthFactorError(JsValue.toUnknown(reason)) {
              setAuthFactorTokenNeeded(true)
            } else {
              onAttemptFailed()
              if errMsg->String.includes("Token is invalid") {
                LoginFormUi.debug("Failed to login due to invalid 2fa token", {error: errMsg})
                setError(l(Lingui.msgTag`Invalid 2FA confirmation code.`))
                setErrorField(#twoFactor)
              } else if (
                errMsg->String.includes("Authentication Required") ||
                  errMsg->String.includes("Invalid identifier or password")
              ) {
                LoginFormUi.debug("Failed to login due to invalid credentials", {error: errMsg})
                setError(l(Lingui.msgTag`Incorrect username or password`))
              } else if NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
                LoginFormUi.warn("Failed to login due to network error", {error: errMsg})
                setError(
                  l(
                    Lingui.msgTag`Unable to contact your service. Please check your Internet connection.`,
                  ),
                )
              } else {
                LoginFormUi.warn("Failed to login", {error: errMsg})
                setError(LoginResetUi.cleanError(reason))
              }
            }
          },
        }: NativeControl.awaitSelection<unit>
      ),
    )
  })

  let onPressNext = async () => {
    if !processing {
      NativeApi.Keyboard.dismiss()
      setError("")
      setErrorField(#none)
      setShowResolveError(false)
      let normalizedIdentifier = identifier->String.toLowerCase->String.trim
      if normalizedIdentifier == "" {
        setError(l(Lingui.msgTag`Please enter your username`))
        setErrorField(#identifier)
      } else if password == "" {
        setError(l(Lingui.msgTag`Please enter your password`))
        setErrorField(#password)
      } else {
        setPhase(#processing)
        let fullIdent = switch serviceDescription {
        | Some(description)
          if !String.includes(normalizedIdentifier, "@") &&
          !String.includes(normalizedIdentifier, ".") &&
          !String.startsWith(normalizedIdentifier, "did:") &&
          Array.length(description.availableUserDomains) > 0 =>
          let matched = ref(false)
          for domain of Array.asIterable(description.availableUserDomains) {
            if normalizedIdentifier->String.endsWith(domain) {
              matched := true
            }
          }
          matched.contents
            ? normalizedIdentifier
            : Handles.createFullHandle(
                normalizedIdentifier,
                description.availableUserDomains->Array.getUnsafe(0),
              )
        | _ => normalizedIdentifier
        }
        // A raw resolution error is handled before any login action. The
        // subsequent confirmation/attempt is outside that catch boundary.
        let resolve = NativeControl.createPreparedAwaitRecovery(
          () => (),
          _ => None,
          (_, ()) => (),
          () => hostingProvider.resolveService(normalizedIdentifier),
          (_, resolved) => Some(resolved),
          (_, reason) => {
            LoginFormUi.debug(
              "Failed to resolve hosting provider",
              {error: JsPromise.stringify(reason)},
            )
            setPhase(#idle)
            setShowResolveError(true)
            None
          },
        )
        switch await resolve() {
        | None => ()
        | Some({service, did}) =>
          let isKnownAccount = switch did {
          | Null.Value(did) => JsArray.some(accounts, account => account.BadgeUi.did == did)
          | Null => false
          }
          let manuallyOverridden = switch hostingProvider.state {
          | Overridden({pdsUrl: _}) => true
          | _ => false
          }
          if !UrlHelpers.isBlueskyHostedUrl(service) && !manuallyOverridden && !isKnownAccount {
            setPhase(#idle)
            setPendingLogin(Some({service, fullIdent, passwordLength: String.length(password)}))
            BadgeUi.openDialog(confirmHostingProviderControl)
          } else {
            await attemptLogin((service, fullIdent))
          }
        }
      }
    }
  }

  let pendingHost = switch pendingLogin {
  | Some(pending) => pending.service
  | None => ""
  }
  let pendingIdentifier = switch pendingLogin {
  | Some(pending) => pending.fullIdent
  | None => ""
  }
  let pendingPasswordLength = switch pendingLogin {
  | Some(pending) => pending.passwordLength
  | None => 0
  }
  let currentOverride = switch hostingProvider.state {
  | Overridden({pdsUrl}) => Null.Value(pdsUrl)
  | _ => Null.null
  }
  let isEmail = switch hostingProvider.state {
  | Email({}) => true
  | _ => false
  }
  let openProvider = () => BadgeUi.openDialog(serverInputControl)
  let onPasswordLayout = () => {
    if !hasFocusedOnce.current {
      hasFocusedOnce.current = true
      // iOS autofill needs both inputs mounted before the initial focus.
      focusInput(initialHandle == "" ? identifierRef : passwordRef)
    }
  }
  let renderProviderIndicator = () =>
    <HostingProviderIndicator state=hostingProvider.state onPress=openProvider />

  <FormContainer testID="loginForm" titleText={Lingui.trans(Lingui.msgTag`Sign in`)}>
    <HostingProviderDialog
      control=serverInputControl
      currentOverride
      isEmail
      onSelectManual={url => {
        hostingProvider.override(url)
        setServiceUrl(url)
      }}
      onSelectAutomatic={() => {
        hostingProvider.clearOverride()
        setServiceUrl(LoginFormUi.defaultService)
      }}
    />
    <ConfirmHostingProviderDialog
      control=confirmHostingProviderControl
      host={UrlHelpers.toNiceHostingUrl(pendingHost)}
      identifier=pendingIdentifier
      passwordLength=pendingPasswordLength
      onConfirm={() =>
        pendingLogin->Option.forEach(pending =>
          attemptLogin((pending.service, pending.fullIdent))->ignore
        )}
    />
    <NativeView>
      <TextFieldUi.LabelText>
        {Lingui.trans(Lingui.msgTag`Username or email`)}
      </TextFieldUi.LabelText>
      <TextFieldUi.Root isInvalid={errorField == #identifier || showUnresolvedError}>
        <TextFieldUi.Icon
          icon={isEmail
            ? SvgIconEnvelope.\"Envelope_Stroke2_Corner0_Rounded"
            : SvgIconAt.\"At_Stroke2_Corner0_Rounded"}
        />
        <LoginFormUi.UsernameInput
          testID="loginUsernameInput"
          inputRef=identifierRef
          label={l(Lingui.msgTag`Username or email address`)}
          placeholder=Null.null
          autoCapitalize=#none
          autoFocus={!AppEnv.isIos && initialHandle == ""}
          autoCorrect=false
          autoComplete=#username
          returnKeyType=#next
          textContentType=#username
          value=identifier
          onChangeText={value => {
            setIdentifier(value)
            setErrorField(#none)
            if showResolveError {
              setShowResolveError(false)
            }
          }}
          onFocus={() => setIdentifierFocused(true)}
          onBlur={() => setIdentifierFocused(false)}
          onSubmitEditing={() => focusInput(passwordRef)}
          blurOnSubmit=false
          editable={!processing}
          accessibilityHint={l(
            Lingui.msgTag`Enter the username or email address you used when you created your account`,
          )}
        />
      </TextFieldUi.Root>
      {showUnresolvedError
        ? <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.leadingSnug,
              RescriptUi.mtSm,
              Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.negative500(theme.palette))}),
            ])}
          >
            {
              let {to, onPress} = RescriptUi.createStaticClick(openProvider)
              Lingui.transWithComponents(
                Lingui.msgTag`We couldn't find an account with that username. Please check that you've typed it correctly, or <0>set your hosting provider manually</0>.`,
                dict{
                  "0": <RescriptUi.StaticLinkSlot
                    label={l(Lingui.msgTag`set your hosting provider manually`)}
                    style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}
                    to
                    onPress
                  />,
                },
              )
            }
          </RescriptUi.Text>
        : React.null}
    </NativeView>

    <NativeView>
      <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`Password`)}</TextFieldUi.LabelText>
      <PasswordField
        isInvalid={errorField == #password}
        testID="loginPasswordInput"
        inputRef={ReactRef.Object(passwordRef)}
        label={l(Lingui.msgTag`Password`)}
        placeholder=Null.null
        autoFocus={!AppEnv.isIos && initialHandle != ""}
        autoComplete=#"current-password"
        returnKeyType=#done
        enablesReturnKeyAutomatically=true
        value=password
        onChangeText={value => {
          setPassword(value)
          setErrorField(#none)
        }}
        onSubmitEditing={_ => onPressNext()->ignore}
        blurOnSubmit=false
        editable={!processing}
        accessibilityHint={l(Lingui.msgTag`Enter your password`)}
        onLayout=?{AppEnv.isIos ? Some(_ => onPasswordLayout()) : None}
      />
      {!authFactorTokenNeeded
        ? <LoginFormUi.Button
            label={l(Lingui.msgTag`Forgot password?`)}
            accessibilityHint={l(
              Lingui.msgTag`Reset your password by sending a code to your email`,
            )}
            style={Style.Array([RescriptUi.mtMd, RescriptUi.selfStart])}
            hoverStyle={Style.Object(dict{"opacity": JsValue.toUnknown(0.5)})}
            hitSlop=RescriptUi.hitSlop10
            onPress=onPressForgotPassword
          >
            <LoginFormUi.ButtonText
              style={Style.Array([Style.Object(theme.atoms.text_contrast_medium)])}
            >
              {Lingui.trans(Lingui.msgTag`Forgot password?`)}
            </LoginFormUi.ButtonText>
          </LoginFormUi.Button>
        : React.null}
    </NativeView>

    {authFactorTokenNeeded
      ? <NativeView>
          <TextFieldUi.LabelText>
            {Lingui.trans(Lingui.msgTag`2FA Confirmation`)}
          </TextFieldUi.LabelText>
          <TokenField
            testID="loginAuthFactorTokenInput"
            autoFocus=true
            autoComplete=#"one-time-code"
            returnKeyType=#done
            blurOnSubmit=false
            value=authFactorToken
            onChangeText={value => {
              setAuthFactorToken(value)
              setErrorField(#none)
            }}
            onSubmitEditing={() => onPressNext()->ignore}
            editable={!processing}
            isInvalid={errorField == #twoFactor}
            accessibilityHint={l(
              Lingui.msgTag`Enter the code from your email or authenticator app`,
            )}
          />
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textSm,
              Style.Object(theme.atoms.text_contrast_medium),
              RescriptUi.mtSm,
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`Enter the sign in code from your email or authenticator app.`,
            )}
          </RescriptUi.Text>
        </NativeView>
      : React.null}

    {if showUnresolvedError {
      React.null
    } else if showResolveError {
      <LoginFormUi.Admonition.Outer kind=#error>
        <LoginFormUi.Admonition.Row>
          <LoginFormUi.Admonition.Icon />
          <LoginFormUi.Admonition.Content>
            <LoginFormUi.Admonition.Text>
              {
                let {to, onPress} = RescriptUi.createStaticClick(openProvider)
                Lingui.transWithComponents(
                  Lingui.msgTag`We couldn’t verify your hosting provider. Check your internet connection, or <0>set your hosting provider manually</0>.`,
                  dict{
                    "0": <RescriptUi.StaticLinkSlot
                      label={l(Lingui.msgTag`Set your hosting provider manually`)}
                      style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}
                      to
                      onPress
                    />,
                  },
                )
              }
            </LoginFormUi.Admonition.Text>
          </LoginFormUi.Admonition.Content>
        </LoginFormUi.Admonition.Row>
      </LoginFormUi.Admonition.Outer>
    } else if error != "" {
      <LoginResetUi.Admonition kind=#error>{React.string(error)}</LoginResetUi.Admonition>
    } else {
      React.null
    }}

    <NativeView
      style={Style.Array([
        RescriptUi.ptMd,
        gtMobile
          ? Style.Array([RescriptUi.justifyBetween, RescriptUi.flexRow, RescriptUi.gapSm])
          : Style.False,
      ])}
    >
      {gtMobile
        ? <>
            <LoginFormUi.Button
              label={l(Lingui.msgTag`Back`)} color=#secondary size=#large onPress=onPressBack
            >
              <LoginFormUi.ButtonText>{Lingui.trans(Lingui.msgTag`Back`)}</LoginFormUi.ButtonText>
            </LoginFormUi.Button>
            <NativeView
              style={Style.Array([
                RescriptUi.flexShrink,
                RescriptUi.justifyCenter,
                RescriptUi.mlAuto,
              ])}
            >
              {renderProviderIndicator()}
            </NativeView>
          </>
        : React.null}
      {switch serviceDescription {
      | None if error != "" =>
        <LoginFormUi.Button
          testID="loginRetryButton"
          label={l(Lingui.msgTag`Retry`)}
          accessibilityHint={l(Lingui.msgTag`Retries signing in`)}
          color=#primary_subtle
          size=#large
          onPress=onPressRetryConnect
        >
          <LoginFormUi.ButtonText>{Lingui.trans(Lingui.msgTag`Retry`)}</LoginFormUi.ButtonText>
        </LoginFormUi.Button>
      | None =>
        <LoginFormUi.Button
          label={l(Lingui.msgTag`Connecting to service…`)}
          size=#large
          color=#secondary
          disabled=true
        >
          <LoginFormUi.ButtonIcon icon=LoginResetUi.loaderIcon />
          <LoginFormUi.ButtonText>
            {Lingui.trans(Lingui.msgTag`Connecting…`)}
          </LoginFormUi.ButtonText>
        </LoginFormUi.Button>
      | Some(_) =>
        <LoginFormUi.Button
          testID="loginNextButton"
          label={l(Lingui.msgTag`Sign in`)}
          accessibilityHint={l(Lingui.msgTag`Navigates to the next screen`)}
          color=#primary
          size=#large
          onPress={() => onPressNext()->ignore}
        >
          <LoginFormUi.ButtonText>{Lingui.trans(Lingui.msgTag`Sign in`)}</LoginFormUi.ButtonText>
          {processing ? <LoginFormUi.ButtonIcon icon=LoginResetUi.loaderIcon /> : React.null}
        </LoginFormUi.Button>
      }}
    </NativeView>
    {AppEnv.isNative
      ? <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.native(Style.Array([RescriptUi.textCenter, RescriptUi.mxAuto])),
            RescriptUi.mtSm,
          ])}
        >
          {
            let {to, onPress} = RescriptUi.createStaticClick(onPressCreateAccount)
            Lingui.transWithComponents(
              Lingui.msgTag`New to Bluesky? <0>Sign up</0>`,
              dict{
                "0": <RescriptUi.StaticLinkSlot
                  label={l(Lingui.msgTag`Sign up`)}
                  style={Style.Array([RescriptUi.textMd, RescriptUi.native(RescriptUi.textCenter)])}
                  to
                  onPress
                />,
              },
            )
          }
        </RescriptUi.Text>
      : React.null}
    {!gtMobile ? renderProviderIndicator() : React.null}
  </FormContainer>
}

let \"LoginForm" = make
