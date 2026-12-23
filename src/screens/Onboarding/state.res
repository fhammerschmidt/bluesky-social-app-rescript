type screen = [
  | #profile
  | #interests
  | #"suggested-accounts"
  | #"suggested-starterpacks"
  | #"find-contacts-intro"
  | #"find-contacts"
  | #finished
]

type direction = Forward | Backward

type screens = {
  profile: bool,
  interests: bool,
  @as("suggested-accounts") suggestedAccounts: bool,
  @as("suggested-starterpacks") suggestedStarterpacks: bool,
  @as("find-contacts-intro") findContactsIntro: bool,
  @as("find-contacts") findContacts: bool,
  finished: bool,
}

type image = {path: string, mime: string, size: float, width: float, height: float}

type creatorState = {
  emoji: OnboardingAvatarTypes.emoji,
  backgroundColor: OnboardingAvatarTypes.avatarColor,
}

type profileResults = {
  isCreatedAvatar: bool,
  image: option<image>,
  imageUri: option<string>,
  imageMime: option<string>,
  creatorState?: creatorState,
}

type interestsResults = {selectedInterests: array<string>}

type state = {
  screens: screens,
  activeStep: screen,
  stepTransitionDirection: direction,
  interestsStepResults: interestsResults,
  profileStepResults: profileResults,
  hasPrev?: bool,
  canGoBack?: bool,
  activeStepIndex?: int,
  totalSteps?: int,
}

@tag("type")
type action =
  | @as("next") Next({})
  | @as("prev") Prev({})
  | @as("skip-contacts") SkipContacts({})
  | @as("finish") Finish({})
  | @as("setInterestsStepResults") SetInterestsStepResults({selectedInterests: array<string>})
  | @as("setProfileStepResults")
  SetProfileStepResults({
      isCreatedAvatar: bool,
      image: option<image>,
      imageUri: option<string>,
      imageMime: string,
      creatorState: option<creatorState>,
    })

type options = {starterPacksStepEnabled: bool, findContactsStepEnabled: bool}

let createInitialOnboardingState = (options: option<options>) => {
  let {starterPacksStepEnabled, findContactsStepEnabled} = options->Option.getOr({
    starterPacksStepEnabled: true,
    findContactsStepEnabled: false,
  })
  {
    screens: {
      profile: true,
      interests: true,
      suggestedAccounts: true,
      suggestedStarterpacks: starterPacksStepEnabled,
      findContactsIntro: findContactsStepEnabled,
      findContacts: findContactsStepEnabled,
      finished: true,
    },
    activeStep: #profile,
    stepTransitionDirection: Forward,
    interestsStepResults: {selectedInterests: []},
    profileStepResults: {
      isCreatedAvatar: false,
      image: None,
      imageUri: Some(""),
      imageMime: Some(""),
    },
  }
}

let getStepOrder = (state: state) => {
  let s = state.screens
  [
    (s.profile, #profile),
    (s.interests, #interests),
    (s.suggestedAccounts, #"suggested-accounts"),
    (s.suggestedStarterpacks, #"suggested-starterpacks"),
    (s.findContactsIntro, #"find-contacts-intro"),
    (s.findContacts, #"find-contacts"),
    (s.finished, #finished),
  ]->Array.filterMap(((enabled, step)) => enabled ? Some(step) : None)
}

type logData = {
  hasPrev: bool,
  activeStep: screen,
  interestsStepResults: interestsResults,
  profileStepResults: profileResults,
}

type logStep = {activeStep: screen}
@module("#/logger") @scope("logger") external log: (string, logData) => unit = "debug"
@module("#/logger") @scope("logger") external logStep: (string, logStep) => unit = "debug"

@set external setCreatorState: (profileResults, option<creatorState>) => unit = "creatorState"

let reducer = (state: state, action: action) => {
  let stepOrder = getStepOrder(state)
  let next = switch action {
  | Next({}) => {
      ...state,
      activeStep: stepOrder
      ->Array.get(stepOrder->Array.indexOf(state.activeStep) + 1)
      ->Option.getOr(state.activeStep),
      stepTransitionDirection: Forward,
    }
  | Prev({}) => {
      ...state,
      activeStep: stepOrder
      ->Array.get(stepOrder->Array.indexOf(state.activeStep) - 1)
      ->Option.getOr(state.activeStep),
      stepTransitionDirection: Backward,
    }
  | SkipContacts({}) => {
      ...state,
      activeStep: stepOrder
      ->Array.get(stepOrder->Array.indexOf(#"find-contacts") + 1)
      ->Option.getOr(#finished),
      stepTransitionDirection: Forward,
    }
  | Finish({}) =>
    createInitialOnboardingState(
      Some({
        starterPacksStepEnabled: state.screens.suggestedStarterpacks,
        findContactsStepEnabled: state.screens.findContacts,
      }),
    )
  | SetInterestsStepResults({selectedInterests}) => {
      ...state,
      interestsStepResults: {selectedInterests: selectedInterests},
    }
  | SetProfileStepResults({isCreatedAvatar, image, imageUri, imageMime, creatorState}) =>
    let profileStepResults = {isCreatedAvatar, image, imageUri, imageMime: Some(imageMime)}
    profileStepResults->setCreatorState(creatorState)
    {...state, profileStepResults}
  }
  let hasPrev = next.activeStep !== #profile
  let result = {...next, hasPrev}
  log(
    "onboarding",
    {
      hasPrev,
      activeStep: result.activeStep,
      interestsStepResults: {selectedInterests: result.interestsStepResults.selectedInterests},
      profileStepResults: result.profileStepResults,
    },
  )
  if state.activeStep !== result.activeStep {
    logStep("onboarding: step changed", {activeStep: result.activeStep})
  }
  result
}

type context = {state: state, dispatch: action => unit}
let context = React.createContext((Null.null: Null.t<context>))
let \"Context" = context
@set external setContextDisplayName: (React.Context.t<'a>, string) => unit = "displayName"
context->setContextDisplayName("OnboardingContext")

type internalState = {state: state, dispatch: action => unit}

// Derives display-only step positions; navigation uses the full order above.
let useOnboardingInternalState = () => {
  let {state, dispatch} = switch React.useContext(context) {
  | Null.Value(ctx) => ctx
  | Null.Null =>
    JsError.throwWithMessage("useOnboardingInternalState must be used within OnboardingContext")
  }
  let derived = React.useMemo1(() => {
    let stepOrder =
      getStepOrder(state)->Array.filter(step => step !== #"find-contacts" && step !== #finished)
    {
      ...state,
      canGoBack: stepOrder->Array.get(0) !== Some(state.activeStep),
      activeStepIndex: stepOrder->Array.indexOf(
        state.activeStep === #"find-contacts" ? #"find-contacts-intro" : state.activeStep,
      ),
      totalSteps: stepOrder->Array.length,
    }
  }, [state])
  {state: derived, dispatch}
}

// The internal-state hook always adds these display-only fields. Expose a
// narrower view of its actual object without rebuilding or casting the state.
type derivedProgress = {canGoBack: bool, activeStepIndex: int, totalSteps: int}
@get external progress: internalState => derivedProgress = "state"
