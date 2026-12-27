module Style = NativeStyle

module Requirement = {
  @react.component
  let make = (~children) =>
    <Reanimated.View
      style={Style.Array([RescriptUi.wFull])}
      layout=?{SignupInfoUi.native(Reanimated.linearTransition)}
      entering=?{SignupInfoUi.native(Reanimated.fadeIn)}
      exiting=?{SignupInfoUi.native(Reanimated.fadeOut)}
    >
      {children}
    </Reanimated.View>
}

module RequirementText = {
  @react.component
  let make = (~children) => {
    let theme = RescriptUi.useTheme()
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textSm,
        RescriptUi.flex1,
        Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.negative500(theme.palette))}),
      ])}
    >
      {children}
    </RescriptUi.Text>
  }
}

@inline(never)
let tooLongMessage = \"MAX_SERVICE_HANDLE_LENGTH" =>
  Lingui.trans(
    Lingui.msgTag`Username cannot be longer than ${Lingui.Text(
      Lingui.pluralOtherText(\"MAX_SERVICE_HANDLE_LENGTH", {other: "# characters"}),
    )}`,
  )

@react.component
let make = () => {
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let theme = RescriptUi.useTheme()
  let {state, dispatch} = SignupState.useSignupContext()
  let (draftValue, setDraftValue) = ReactState.useStringState(state.handle)
  let isNextLoading = UseThrottledValue.useThrottledValue(state.isLoading, 500.0)
  let sift = Sift.useSift({offset: RescriptUi.padding(RescriptUi.pXs), placement: #"bottom-start"})
  let validCheck = Handles.validateServiceHandle(draftValue, state.userDomain)
  let serviceDid = state.serviceDescription->Option.map(info => info.did)->Option.getOr("UNKNOWN")
  let birthDate = state.dateOfBirth->Option.map(Date.toISOString)->Option.getOr("")
  let availability = HandleAvailability.useHandleAvailabilityQuery(
    {
      username: draftValue,
      serviceDid,
      serviceDomain: state.userDomain,
      birthDate,
      email: state.email,
      enabled: validCheck.overall,
    },
    None,
  )
  let debouncedDraftValue = availability["debouncedUsername"]
  let queryEnabled = availability["enabled"]
  let query = availability["query"]
  let latest = ReactQuery.fullData(query)
  let isPending = ReactQuery.fullPendingObserved(query)
  let onNextPress = NativeControl.createSelectedAwaitFinallyGuard(() => {
    let handle = String.trim(draftValue)
    dispatch(SetHandle({value: handle}))
    if !validCheck.overall {
      None
    } else {
      dispatch(SetIsLoading({value: true}))
      let serviceDid =
        state.serviceDescription->Option.map(info => info.did)->Option.getOr("UNKNOWN")
      let advance = ref(false)
      Some(
        (
          {
            start: () =>
              HandleAvailability.checkHandleAvailability(
                Handles.createFullHandle(handle, state.userDomain),
                serviceDid,
                {},
              ),
            onSuccess: result =>
              switch result {
              | HandleAvailability.Available(_) =>
                PostUi.metric(
                  analytics,
                  "signup:handleAvailable",
                  dict{"typeahead": JsValue.toUnknown(false)},
                )
                advance.contents = true
              | Unavailable(_) =>
                PostUi.metric(
                  analytics,
                  "signup:handleTaken",
                  dict{"typeahead": JsValue.toUnknown(false)},
                )
                dispatch(
                  SetError({
                    value: translate(Lingui.msgTag`That username is already taken`),
                    field: #handle,
                  }),
                )
                dispatch(SetIsLoading({value: false}))
              },
            onFailure: reason => {
              SignupHandleUi.logError(
                "Failed to check handle availability on next press",
                {"safeMessage": reason},
              )
              advance.contents = true
            },
            onFinally: () =>
              if advance.contents {
                dispatch(SetIsLoading({value: false}))
                let phoneVerificationRequired =
                  state.serviceDescription->Option.flatMap(info => info.phoneVerificationRequired)
                PostUi.metric(
                  analytics,
                  "signup:nextPressed",
                  dict{
                    "activeStep": JsValue.toUnknown(state.activeStep),
                    "phoneVerificationRequired": JsValue.toUnknown(phoneVerificationRequired),
                  },
                )
                if phoneVerificationRequired === Some(true) {
                  dispatch(Next({}))
                } else {
                  dispatch(Submit({task: {verificationCode: None, mutableProcessed: false}}))
                }
              },
          }: NativeControl.awaitFinallySelection<HandleAvailability.result>
        ),
      )
    }
  })
  let onBackPress = () => {
    dispatch(SetHandle({value: String.trim(draftValue)}))
    dispatch(Prev({}))
    PostUi.metric(
      analytics,
      "signup:backPressed",
      dict{"activeStep": JsValue.toUnknown(state.activeStep)},
    )
  }
  let taken = if !isPending && queryEnabled {
    latest->Option.map(result =>
      switch result {
      | HandleAvailability.Unavailable(_) => true
      | Available(_) => false
      }
    )
  } else {
    Some(false)
  }
  let isHandleTaken = taken->Option.getOr(false)
  let isNotReady = isPending || draftValue !== debouncedDraftValue
  let isNextDisabled = !validCheck.overall || state.error !== "" || isNotReady ? Some(true) : taken
  let textFieldInvalid =
    isHandleTaken ||
    !validCheck.frontLengthNotTooLong ||
    !validCheck.handleChars ||
    !validCheck.hyphenStartOrEnd ||
    !validCheck.totalLength
  let target = Sift.inputTarget(sift)
  <>
    <NativeView.AnchorLayout
      collapsable=false
      ref=?{AppEnv.isWeb ? Some(Sift.refs(sift).setAnchor) : None}
      onLayout=?{AppEnv.isWeb ? Some(() => Sift.updatePosition(sift)->ignore) : None}
      style={Style.Array([RescriptUi.gapSm, RescriptUi.ptLg, RescriptUi.z10])}
    >
      <NativeView>
        <TextFieldUi.Root isInvalid=textFieldInvalid>
          <TextFieldUi.Icon icon=SvgIconAt.\"At_Stroke2_Corner0_Rounded" />
          <SignupHandleUi.Input
            role=?{AppEnv.isWeb ? Some(target.role) : None}
            ariaControls=?{AppEnv.isWeb ? Some(target.ariaControls) : None}
            ariaExpanded=?{AppEnv.isWeb ? Some(target.ariaExpanded) : None}
            ariaAutocomplete=?{AppEnv.isWeb ? Some(target.ariaAutocomplete) : None}
            inputRef=?{AppEnv.isWeb ? Some(target.ref) : None}
            testID="handleInput"
            onChangeText={value => {
              if state.error !== "" {
                dispatch(SetError({value: ""}))
              }
              setDraftValue(String.toLocaleLowerCase(value))
            }}
            label=state.userDomain
            value=draftValue
            keyboardType=#"ascii-capable"
            autoCapitalize=#none
            autoCorrect=false
            autoFocus=true
            autoComplete=#off
          />
          {draftValue !== ""
            ? <SignupHandleUi.GhostText value=state.userDomain>
                {React.string(draftValue)}
              </SignupHandleUi.GhostText>
            : React.null}
          {switch latest {
          | Some(HandleAvailability.Available(_)) =>
            <NativeView
              testID="handleAvailableCheck"
              accessible=true
              accessibilityLabel={translate(Lingui.msgTag`Username is available`)}
              accessibilityHint=""
              style=RescriptUi.z20
            >
              {React.jsx(
                SvgIconCheck.\"Check_Stroke2_Corner0_Rounded",
                dict{
                  "style": JsValue.toUnknown(
                    Style.Object(
                      dict{"color": JsValue.toUnknown(RescriptUi.positive500(theme.palette))},
                    ),
                  ),
                },
              )}
            </NativeView>
          | _ => React.null
          }}
        </TextFieldUi.Root>
      </NativeView>
      <Reanimated.LayoutConfig skipEntering=true skipExiting=true>
        <NativeView
          style={Style.Array([
            RescriptUi.gapXs,
            Style.Object(dict{"minHeight": JsValue.toUnknown(21)}),
          ])}
        >
          {state.error !== ""
            ? <Requirement>
                <RequirementText>{React.string(state.error)}</RequirementText>
              </Requirement>
            : React.null}
          {switch latest {
          | Some(HandleAvailability.Unavailable({?suggestions}))
            if isHandleTaken && validCheck.overall =>
            <>
              <Requirement>
                <RequirementText>
                  {Lingui.trans(
                    Lingui.msgTag`${Lingui.Text(
                      Handles.createFullHandle(draftValue, state.userDomain),
                    )} is not available`,
                  )}
                </RequirementText>
              </Requirement>
              {switch suggestions {
              | Some(suggestions) if Array.length(suggestions) > 0 =>
                <HandleSuggestions
                  sift
                  suggestions
                  onSelect={suggestion => {
                    setDraftValue(
                      String.slice(
                        suggestion.handle,
                        ~start=0,
                        ~end=-String.length(state.userDomain),
                      ),
                    )
                    PostUi.metric(
                      analytics,
                      "signup:handleSuggestionSelected",
                      dict{"method": JsValue.toUnknown(suggestion.method)},
                    )
                  }}
                />
              | _ => React.null
              }}
            </>
          | _ => React.null
          }}
          {!validCheck.handleChars || !validCheck.hyphenStartOrEnd
            ? <Requirement>
                <RequirementText>
                  {!validCheck.hyphenStartOrEnd
                    ? Lingui.trans(Lingui.msgTag`Username cannot begin or end with a hyphen`)
                    : Lingui.trans(
                        Lingui.msgTag`Username must only contain letters (a-z), numbers, and hyphens`,
                      )}
                </RequirementText>
              </Requirement>
            : React.null}
          <Requirement>
            {!validCheck.frontLengthNotTooLong || !validCheck.totalLength
              ? <RequirementText>
                  {tooLongMessage(Int.toFloat(Handles.\"MAX_SERVICE_HANDLE_LENGTH"))}
                </RequirementText>
              : React.null}
          </Requirement>
        </NativeView>
      </Reanimated.LayoutConfig>
    </NativeView.AnchorLayout>
    <Reanimated.View layout=?{SignupInfoUi.native(Reanimated.linearTransition)}>
      <BackNextButtons
        isLoading=isNextLoading
        ?isNextDisabled
        onBackPress
        onNextPress={() => onNextPress()->ignore}
      />
    </Reanimated.View>
  </>
}

let \"StepHandle" = make
