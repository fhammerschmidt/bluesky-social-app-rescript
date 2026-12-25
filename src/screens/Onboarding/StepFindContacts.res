module SafeAreaView = NativeSafeArea.Edged
module AnimationConfig = Reanimated.LayoutConfig

type props = {flowState: ContactsFlowState.state, flowDispatch: ContactsFlowState.action => unit}

let \"StepFindContacts" = React.component((props: props) => {
  let {flowState, flowDispatch} = props
  let {dispatch} = State.useOnboardingInternalState()
  let ax = PostUi.useAnalytics()
  Once.useCallOnce(Some(() => PostUi.metric(ax, "onboarding:contacts:begin", dict{})))(None)
  let (transitionDirection, setTransitionDirection) = ReactState.useVariantState(#Forward)
  let isFinalStep = ContactsFlowState.step(flowState) === "4: view matches"
  let onSkip = React.useCallback3(() => {
    if !isFinalStep {
      PostUi.metric(ax, "onboarding:contacts:skipPressed", dict{})
    }
    dispatch(State.Next({}))
  }, (dispatch, isFinalStep, ax))
  let canGoBack = ContactsFlowState.step(flowState) === "2: verify number"
  let onBack = React.useCallback3(() => {
    if canGoBack {
      setTransitionDirection(#Backward)
      flowDispatch(ContactsFlowState.Back({}))
      Timer.setTimeoutDefault(() => setTransitionDirection(#Forward))->ignore
    } else {
      dispatch(State.Prev({}))
    }
  }, (dispatch, flowDispatch, canGoBack))
  <SafeAreaView edges={[#left, #top, #right]}>
    <AnimationConfig skipEntering=true skipExiting=true>
      <OnboardingContactsUi.ScreenTransition
        key={ContactsFlowState.step(flowState)} direction=transitionDirection
      >
        <FindContactsFlow
          context=#Onboarding state=flowState dispatch=flowDispatch onCancel=onSkip onBack=onBack
        />
      </OnboardingContactsUi.ScreenTransition>
    </AnimationConfig>
  </SafeAreaView>
})

let make = \"StepFindContacts"
