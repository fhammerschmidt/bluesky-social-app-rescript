module U = OnboardingRootUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Portal = U.Portal
module Transition = U.Transition

module ControlsProvider = {
  let make = Layout.\"OnboardingControls".provider
}

module HeaderProvider = {
  let make = Layout.\"OnboardingHeaderSlot".provider
}

module OnboardingLayout = {
  let make = Layout.\"Layout"
}

module StepContacts = {
  let make = StepFindContacts.\"StepFindContacts"
}

module StepContactsIntro = {
  let make = StepFindContactsIntro.\"StepFindContactsIntro"
}

type props = {key?: string}

let \"Onboarding" = React.component((_props: props) => {
  let t = Ui.useTheme()
  let ax = PostUi.useAnalytics()
  let {contentLanguages} = U.useLanguagePrefs()
  let probablySpeaksEnglish = React.useMemo1(
    () =>
      contentLanguages->Array.length === 0 ||
        Bindings.LanguageMatch.basicFilterMany("en", contentLanguages)->Array.length > 0,
    [contentLanguages],
  )
  // Starter packs are currently geared toward English-speaking accounts.
  let showSuggestedStarterpacks = U.env !== "e2e" && probablySpeaksEnglish
  let findContactsEnabled = CountryAllowlist.useIsFindContactsFeatureEnabledBasedOnGeolocation()
  let showFindContacts =
    U.env !== "e2e" &&
    U.isNative &&
    findContactsEnabled &&
    !PostUi.enabled(PostUi.features(ax), U.importContactsDisable(PostUi.features(ax)))
  let (state, dispatch) = React.useReducerWithMapState(
    State.reducer,
    Some({
      State.starterPacksStepEnabled: showSuggestedStarterpacks,
      findContactsStepEnabled: showFindContacts,
    }),
    State.createInitialOnboardingState,
  )
  let (contactsFlowState, contactsFlowDispatch) = ContactsFlowState.useFindContactsFlowState(None)
  let value: State.context = React.useMemo2(
    (): State.context => {state, dispatch},
    (state, dispatch),
  )
  <Portal>
    <View style={Style.Array([Ui.absolute, OnboardingLayoutUi.inset0, Style.Object(t.atoms.bg)])}>
      <ControlsProvider>
        <HeaderProvider>
          {React.jsx(
            React.Context.provider(State.\"Context"),
            {
              value: Null.make(value),
              children: <Transition
                key={state.activeStep :> string}
                direction=state.stepTransitionDirection
                style=Ui.flex1
              >
                {switch state.activeStep {
                // Contact flow intentionally sits outside the normal layout.
                | #"find-contacts" =>
                  <StepContacts flowState=contactsFlowState flowDispatch=contactsFlowDispatch />
                | step =>
                  <OnboardingLayout>
                    {switch step {
                    | #profile => <U.StepProfile />
                    | #interests => <U.StepInterests />
                    | #"suggested-accounts" => <U.StepSuggestedAccounts />
                    | #"suggested-starterpacks" => <StepSuggestedStarterpacks />
                    | #"find-contacts-intro" => <StepContactsIntro />
                    | #finished => <U.StepFinished />
                    | _ => React.null
                    }}
                  </OnboardingLayout>
                }}
              </Transition>,
            },
          )}
        </HeaderProvider>
      </ControlsProvider>
    </View>
  </Portal>
})
