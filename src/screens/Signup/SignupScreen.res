module Style = NativeStyle

module SignupContext = {
  let make = React.Context.provider(SignupState.signupContext)
}

module SignupKeyboardAvoidingView = {
  @react.component
  let make = (~enabled, ~children) =>
    if enabled {
      <NativeKeyboardController.AvoidingView
        behavior=#padding style=RescriptUi.flex1 automaticOffset=true
      >
        {children}
      </NativeKeyboardController.AvoidingView>
    } else {
      <NativeView style=RescriptUi.flex1>{children}</NativeView>
    }
}

let stepNumber = step =>
  switch step {
  | SignupState.Info => 1.0
  | Handle => 2.0
  | Captcha => 3.0
  }

@inline(never)
let stepTotal = (serviceDescription: option<SignupState.serviceDescription>) =>
  switch serviceDescription {
  | Some(info) if info.phoneVerificationRequired !== Some(true) => "2"
  | _ => "3"
  }

@react.component
let make = (~onPressBack) => {
  let analytics = PostUi.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let (state, dispatch) = React.useReducer(
    SignupState.reducer,
    {...SignupState.initialState, analytics: Some(analytics)},
  )
  let {gtMobile} = RescriptUi.useBreakpoints()
  let submit = SignupState.useSubmitSignup()
  React.useEffect1(() => {
    dispatch(SetAnalytics({value: analytics}))
    None
  }, [analytics])
  let activeStarterPack = StarterPackLandingUi.useActiveStarterPack()
  let {
    data: starterPack,
    isFetching: isFetchingStarterPack,
    isError: isErrorStarterPack,
  } = StarterPackQueries.useStarterPackQuery({
    uri: activeStarterPack->Option.map(pack => pack.uri),
    did: None,
    rkey: None,
  })
  let (isFetchedAtMount, _) = ReactState.useBoolState(JsValue.isTruthy(starterPack))
  let serviceQuery = Service.useServiceQuery(state.serviceUrl)
  let serviceInfo = ReactQuery.fullData(serviceQuery)
  let isFetching = ReactQuery.fullFetchingObserved(serviceQuery)
  let isError = ReactQuery.fullErrorFlagObserved(serviceQuery)
  let refetch = ReactQuery.fullRefetch(serviceQuery)
  React.useEffect1(() => {
    dispatch(SetIsLoading({value: isFetching}))
    None
  }, [isFetching])
  React.useEffect3(() => {
    if isError {
      dispatch(SetServiceDescription({value: None}))
      dispatch(
        SetError({
          value: l(
            Lingui.msgTag`Unable to contact your service. Please check your Internet connection.`,
          ),
        }),
      )
    } else {
      serviceInfo->Option.forEach(serviceInfo => {
        dispatch(SetServiceDescription({value: Some(serviceInfo)}))
        dispatch(SetError({value: ""}))
      })
    }
    None
  }, (l, serviceInfo, isError))
  React.useEffect3(() => {
    switch state.pendingSubmit {
    | Null.Value(task) if !task.mutableProcessed =>
      // The submitted task is intentionally shared between renders; mark it once.
      task.mutableProcessed = true
      submit(state, dispatch)->ignore
    | _ => ()
    }
    None
  }, (state, dispatch, submit))
  React.useEffect0(() => {
    let subscription = NativeApi.AppState.addChangeListener(next =>
      if next === #background {
        dispatch(IncrementBackgroundCount({}))
      }
    )
    Some(() => NativeApi.AppState.remove(subscription))
  })
  React.useEffect0(() => {
    if AppEnv.isAndroid {
      DeviceAttest.warmupIntegrity(SignupRootUi.gcpProjectId)
      ->JsPromise.catchRaw(SignupRootUi.logError)
      ->ignore
    }
    None
  })
  let starterPackCard = switch (activeStarterPack, starterPack) {
  | (Some(activePack), Nullable.Value(pack)) if activePack.uri !== "" && !isFetchingStarterPack =>
    switch LexiconBindings.asType(
      LexiconBindings.starterPack,
      RescriptAtproto.StarterPackView.record(pack),
    ) {
    | Nullable.Value(record) =>
      <Reanimated.View entering=?{isFetchedAtMount ? None : Some(Reanimated.fadeIn)}>
        <SignupRootUi.LinearGradientBackground
          style={Style.Array([
            RescriptUi.mxLg,
            RescriptUi.pLg,
            RescriptUi.gapSm,
            RescriptUi.roundedSm,
          ])}
        >
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.fontSemiBold,
              RescriptUi.textXl,
              Style.Object(dict{"color": JsValue.toUnknown("white")}),
            ])}
          >
            {React.string(record.name)}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([Style.Object(dict{"color": JsValue.toUnknown("white")})])}
          >
            {switch RescriptAtproto.StarterPackView.feeds(pack) {
            | Nullable.Value(feeds) if Array.length(feeds) > 0 =>
              Lingui.trans(
                Lingui.msgTag`You'll follow the suggested users and feeds once you finish creating your account!`,
              )
            | _ =>
              Lingui.trans(
                Lingui.msgTag`You'll follow the suggested users once you finish creating your account!`,
              )
            }}
          </RescriptUi.Text>
        </SignupRootUi.LinearGradientBackground>
      </Reanimated.View>
    | _ => React.null
    }
  | _ => React.null
  }
  <Reanimated.View
    exiting=?{SignupInfoUi.native(Reanimated.duration(Reanimated.fadeIn, 90.0))}
    style=RescriptUi.flex1
  >
    <SignupContext value={Some({state, dispatch})}>
      <SignupKeyboardAvoidingView enabled={state.activeStep !== SignupState.Captcha}>
        <SignupRootUi.LoggedOutLayout
          leadin=""
          title={l(Lingui.msgTag`Create account`)}
          description={l(Lingui.msgTag`We’re so excited to have you join us!`)}
          scrollable=true
        >
          <NativeView testID="createAccount" style=RescriptUi.flex1>
            {starterPackCard}
            <Reanimated.LayoutConfig skipEntering=true>
              <ScreenTransitionUi
                key={Float.toString(stepNumber(state.activeStep) - 1.0)}
                direction=state.screenTransitionDirection
                style=RescriptUi.flex1
              >
                <NativeView
                  style={Style.Array([RescriptUi.flex1, RescriptUi.pxXl, RescriptUi.pt2xl])}
                >
                  <NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.pb3xl])}>
                    <RescriptUi.Text
                      style={Style.Array([
                        RescriptUi.fontSemiBold,
                        Style.Object(theme.atoms.text_contrast_medium),
                      ])}
                    >
                      {Lingui.trans(
                        Lingui.msg({
                          message: Lingui.macroTemplate`Step ${Lingui.Number(
                            stepNumber(state.activeStep),
                          )} of ${Lingui.Text(stepTotal(state.serviceDescription))}`,
                        }),
                      )}
                    </RescriptUi.Text>
                    <RescriptUi.Text
                      style={Style.Array([RescriptUi.text3xl, RescriptUi.fontSemiBold])}
                    >
                      {switch state.activeStep {
                      | Info => Lingui.trans(Lingui.msgTag`Your account`)
                      | Handle => Lingui.trans(Lingui.msgTag`Choose your username`)
                      | Captcha => Lingui.trans(Lingui.msgTag`Complete the challenge`)
                      }}
                    </RescriptUi.Text>
                  </NativeView>
                  {switch state.activeStep {
                  | Info =>
                    <SignupStepInfo
                      onPressBack
                      isLoadingStarterPack={isFetchingStarterPack && !isErrorStarterPack}
                      isServerError=isError
                      refetchServer={() => refetch()->ignore}
                    />
                  | Handle => <SignupRootUi.StepHandle />
                  | Captcha => <SignupRootUi.StepCaptcha />
                  }}
                  <Divider />
                  <NativeView
                    style={Style.Array([
                      RescriptUi.wFull,
                      RescriptUi.pyLg,
                      RescriptUi.flexRow,
                      RescriptUi.flexWrap,
                      RescriptUi.gapMd,
                      RescriptUi.alignCenter,
                    ])}
                  >
                    <SignupRootUi.AppLanguageDropdown />
                    <NativeView
                      style={gtMobile
                        ? Style.Array([
                            RescriptUi.flex1,
                            RescriptUi.flex,
                            RescriptUi.flexRow,
                            RescriptUi.justifyEnd,
                          ])
                        : Style.Array([RescriptUi.flexShrink])}
                    >
                      <RescriptUi.Text
                        style={Style.Array([
                          Style.Object(theme.atoms.text_contrast_medium),
                          gtMobile ? Style.False : RescriptUi.textMd,
                          Style.Object(
                            dict{"paddingInline": JsValue.toUnknown(SignupRootUi.spaceSm)},
                          ),
                        ])}
                      >
                        {Lingui.trans(Lingui.msgTag`Having trouble?`)}
                        {React.string(" ")}
                        <RescriptUi.InlineLinkText
                          label={l(Lingui.msgTag`Contact support`)}
                          to={SignupRootUi.feedbackFormUrl({"email": state.email})}
                          style={Style.Array([gtMobile ? Style.False : RescriptUi.textMd])}
                        >
                          {Lingui.trans(Lingui.msgTag`Contact support`)}
                        </RescriptUi.InlineLinkText>
                      </RescriptUi.Text>
                    </NativeView>
                  </NativeView>
                </NativeView>
              </ScreenTransitionUi>
            </Reanimated.LayoutConfig>
          </NativeView>
        </SignupRootUi.LoggedOutLayout>
      </SignupKeyboardAvoidingView>
    </SignupContext>
  </Reanimated.View>
}

let \"Signup" = make
