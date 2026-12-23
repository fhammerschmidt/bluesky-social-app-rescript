module U = OnboardingContactsUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle

type prefs = {contentLanguages: array<string>}
@module("#/state/preferences") external useLanguagePrefs: unit => prefs = "useLanguagePrefs"
@module("#/env") external env: string = "ENV"
@module("#/env") external isNative: bool = "IS_NATIVE"

@module("#/components/contacts/country-allowlist")
external useContactsGeolocationEnabled: unit => bool =
  "useIsFindContactsFeatureEnabledBasedOnGeolocation"

@get external importContactsDisable: PostUi.features => string = "ImportContactsOnboardingDisable"

@module("#/components/contacts/state")
external useFindContactsFlowState: unit => (U.flowState, U.flowAction => unit) =
  "useFindContactsFlowState"

module Portal = {
  type props = {children: React.element}
  @module("#/components/Portal") external make: React.component<props> = "Portal"
}

module Transition = {
  type props = {direction: State.direction, style: Style.t, children: React.element}

  @module("#/components/ScreenTransition")
  external make: React.component<props> = "ScreenTransition"
}

type emptyProps = {key?: string}

module StepProfile = {
  @module("#/screens/Onboarding/StepProfile")
  external make: React.component<emptyProps> = "StepProfile"
}

module StepInterests = {
  @module("#/screens/Onboarding/StepInterests")
  external make: React.component<emptyProps> = "StepInterests"
}

module StepSuggestedAccounts = {
  @module("#/screens/Onboarding/StepSuggestedAccounts")
  external make: React.component<emptyProps> = "StepSuggestedAccounts"
}

module StepFinished = {
  @module("#/screens/Onboarding/StepFinished")
  external make: React.component<emptyProps> = "StepFinished"
}
