module U = OnboardingContactsUi
module SafeAreaView = Bindings.NativeSafeArea.Edged
module AnimationConfig = Bindings.Reanimated.LayoutConfig

type props = {flowState: U.flowState, flowDispatch: U.flowAction => unit}

let \"StepFindContacts" = React.component((props: props) => {
  let {flowState, flowDispatch} = props
  let {dispatch} = State.useOnboardingInternalState()
  let ax = PostUi.useAnalytics()
  Once.useCallOnce(Some(() => PostUi.metric(ax, "onboarding:contacts:begin", dict{})))(None)
  let (transitionDirection, setTransitionDirection) = Bindings.ReactState.useVariantState(#Forward)
  let isFinalStep = flowState.step === "4: view matches"
  let onSkip = React.useCallback3(() => {
    if !isFinalStep {
      PostUi.metric(ax, "onboarding:contacts:skipPressed", dict{})
    }
    dispatch(State.Next({}))
  }, (dispatch, isFinalStep, ax))
  let canGoBack = flowState.step === "2: verify number"
  let onBack = React.useCallback3(() => {
    if canGoBack {
      setTransitionDirection(#Backward)
      flowDispatch(U.Back({}))
      Bindings.Timer.setTimeoutDefault(() => setTransitionDirection(#Forward))->ignore
    } else {
      dispatch(State.Prev({}))
    }
  }, (dispatch, flowDispatch, canGoBack))
  <SafeAreaView edges={[#left, #top, #right]}>
    <AnimationConfig skipEntering=true skipExiting=true>
      <U.ScreenTransition key=flowState.step direction=transitionDirection>
        <FindContactsFlow
          context=#Onboarding state=flowState dispatch=flowDispatch onCancel=onSkip onBack=onBack
        />
      </U.ScreenTransition>
    </AnimationConfig>
  </SafeAreaView>
})
