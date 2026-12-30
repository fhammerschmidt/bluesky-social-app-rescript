module Style = NativeStyle

type attestation = {token?: string, payload?: string}
@unboxed type attestResult = Attestation(attestation) | @as("timeout") Timeout

type phase = Attesting | Attested(attestation)
type challengePhase = Solving | Submitted

let captchaPath =
  AppEnv.isWeb || AppEnv.gcpProjectId === 0.0 ? "/gate/signup" : "/gate/signup/attempt-attest"

let attestTimeout = 10000.0
let stepMinHeight = Style.Object(dict{"minHeight": JsValue.toUnknown(510)})

@module("#/logger") @scope("logger") external debug: string => unit = "debug"
@module("#/logger") @scope("logger") external logError: JsPromise.reason => unit = "error"

@module("#/logger") @scope("logger")
external logErrorWithCause: (string, {"safeMessage": unknown}) => unit = "error"

let base64UrlEncode = data => {
  let bytes = JsBytes.makeTextEncoder()->JsBytes.encodeUtf8(data)
  JsBytes.toBinaryString(bytes)
  ->JsValue.base64EncodeBinary
  ->String.replaceRegExp(/\+/g, "-")
  ->String.replaceRegExp(/\//g, "_")
  ->String.replaceRegExp(/[=]/g, "")
}

let prepare = () => debug("trying to generate attestation token...")

let onAttestationFailure = (_, reason) => {
  logError(reason)
  Attestation({})
}

let generateIos = NativeControl.createPreparedAwaitRecovery(
  prepare,
  _ => None,
  (_, _) => (),
  () => {
    debug("starting to generate devicecheck token...")
    DeviceAttest.getDeviceCheckToken()
  },
  (_, token) => {
    debug(`generated devicecheck token: ${token}`)
    Attestation({token: token})
  },
  onAttestationFailure,
)

let generateAndroid = NativeControl.createPreparedAwaitRecovery(
  prepare,
  _ => None,
  (_, _) => (),
  () => DeviceAttest.getIntegrityToken("signup"),
  (_, {token, payload}) => Attestation({token, payload: base64UrlEncode(payload)}),
  onAttestationFailure,
)

let generateAttestation = () => AppEnv.isIos ? generateIos() : generateAndroid()

module Inner = {
  @react.component
  let make = (~token=?, ~payload=?) => {
    let {translate: l} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let theme = RescriptUi.useTheme()
    let themeName = RescriptUi.themeName(theme)
    let {state, dispatch} = SignupState.useSignupContext()
    let (phase, setPhase) = React.useState(() => Solving)
    let stateParam = React.useMemo0(() => Nanoid.nonSecureWithSize(15))
    let url = React.useMemo7(() => {
      let url = Url.make(state.serviceUrl)
      Url.setPathname(url, captchaPath)
      let params = Url.searchParams(url)
      Url.set(params, "handle", Handles.createFullHandle(state.handle, state.userDomain))
      Url.set(params, "state", stateParam)
      Url.set(params, "colorScheme", themeName)
      if AppEnv.isNative {
        switch token {
        | Some(token) if token !== "" =>
          Url.set(params, "platform", NativeApi.Platform.os :> string)
          Url.set(params, "token", token)
          if AppEnv.isAndroid {
            payload
            ->Option.filter(payload => payload !== "")
            ->Option.forEach(payload => Url.set(params, "payload", payload))
          }
        | _ => ()
        }
      }
      Url.href(url)
    }, (state.serviceUrl, state.handle, state.userDomain, stateParam, themeName, token, payload))
    let onSuccess = React.useCallback2(code => {
      setPhase(_ => Submitted)
      PostUi.metric(analytics, "signup:captchaSuccess", dict{})
      dispatch(Submit({task: {verificationCode: Some(code), mutableProcessed: false}}))
    }, (analytics, dispatch))
    let onError = React.useCallback3(error => {
      dispatch(SetError({value: l(Lingui.msgTag`Error receiving captcha response.`)}))
      let (reason, host, statusCode, safeMessage) = switch error {
      | CaptchaWebViewTypes.StateMismatch({host}) => (
          "state-mismatch",
          host,
          None,
          JsValue.toUnknown("state-mismatch"),
        )
      | WebviewError({host, cause}) => ("webview-error", host, None, cause)
      | HttpError({host, statusCode, cause}) => ("http-error", host, Some(statusCode), cause)
      }
      PostUi.metric(
        analytics,
        "signup:captchaFailure",
        dict{
          "reason": JsValue.toUnknown(reason),
          "host": JsValue.toUnknown(host),
          "statusCode": JsValue.toUnknown(statusCode),
        },
      )
      logErrorWithCause("Signup: captcha response error", {"safeMessage": safeMessage})
    }, (l, analytics, dispatch))
    let onSlow = React.useCallback1(
      () => PostUi.metric(analytics, "signup:captchaSlow", dict{}),
      [analytics],
    )
    let onBlockedLoad = React.useCallback1(
      (host, isTopFrame) =>
        PostUi.metric(
          analytics,
          "signup:captchaBlockedLoad",
          dict{"host": JsValue.toUnknown(host), "isTopFrame": JsValue.toUnknown(isTopFrame)},
        ),
      [analytics],
    )
    let onBackPress = React.useCallback2(() => {
      PostUi.metric(
        analytics,
        "signup:captchaBackPress",
        dict{"phase": JsValue.toUnknown("challenge")},
      )
      dispatch(Prev({}))
    }, (analytics, dispatch))
    <>
      <NativeView style={Style.Array([RescriptUi.gapLg, RescriptUi.ptLg])}>
        <NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.overflowHidden,
            stepMinHeight,
            phase === Submitted
              ? Style.Array([RescriptUi.alignCenter, RescriptUi.justifyCenter])
              : Style.False,
          ])}
        >
          {switch phase {
          | Solving =>
            <CaptchaWebView url stateParam state onSuccess onError onSlow onBlockedLoad />
          | Submitted => <NativeControls.BareActivityIndicator size=#large />
          }}
        </NativeView>
        {state.error !== ""
          ? <SignupInfoUi.Admonition kind=#error>
              {React.string(state.error)}
            </SignupInfoUi.Admonition>
          : React.null}
      </NativeView>
      <BackNextButtons hideNext=true isLoading=state.isLoading onBackPress />
    </>
  }
}

module Native = {
  @react.component
  let make = () => {
    let analytics = PostUi.useAnalytics()
    let {dispatch} = SignupState.useSignupContext()
    let (phase, setPhase) = React.useState(() => Attesting)
    React.useEffect1(() => {
      let cancelled = ref(false)
      let timer = ref(None)
      let clearTimer = () =>
        timer.contents->Option.filter(JsValue.isTruthy)->Option.forEach(Timer.clearTimeout)
      let timeout = Promise.make((resolve, _) =>
        timer.contents = Some(Timer.setTimeout(() => resolve(Timeout), attestTimeout))
      )
      JsPromise.race([generateAttestation(), timeout])
      ->Promise.thenResolve(result => {
        clearTimer()
        if !cancelled.contents {
          switch result {
          | Timeout =>
            PostUi.metric(analytics, "signup:attestTimeout", dict{})
            setPhase(_ => Attested({}))
          | Attestation(value) => setPhase(_ => Attested(value))
          }
        }
      })
      ->ignore
      Some(
        () => {
          cancelled.contents = true
          clearTimer()
        },
      )
    }, [analytics])
    let onBackPress = React.useCallback2(() => {
      PostUi.metric(
        analytics,
        "signup:captchaBackPress",
        dict{"phase": JsValue.toUnknown("attesting")},
      )
      dispatch(Prev({}))
    }, (analytics, dispatch))
    switch phase {
    | Attesting =>
      <>
        <NativeView style={Style.Array([RescriptUi.gapLg, RescriptUi.ptLg])}>
          <NativeView
            style={Style.Array([
              RescriptUi.wFull,
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
              stepMinHeight,
            ])}
          >
            <NativeControls.BareActivityIndicator size=#large />
          </NativeView>
        </NativeView>
        <BackNextButtons hideNext=true onBackPress />
      </>
    | Attested({?token, ?payload}) => <Inner ?token ?payload />
    }
  }
}

@react.component
let make = () => AppEnv.isWeb ? <Inner /> : <Native />

let \"StepCaptcha" = make
let \"StepCaptchaNative" = Native.make
