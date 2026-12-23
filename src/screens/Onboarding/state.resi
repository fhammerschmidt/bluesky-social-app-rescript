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

let createInitialOnboardingState: option<options> => state
let reducer: (state, action) => state
type context = {state: state, dispatch: action => unit}
let \"Context": React.Context.t<Null.t<context>>
type internalState = private {state: state, dispatch: action => unit}
let useOnboardingInternalState: unit => internalState

type derivedProgress = {canGoBack: bool, activeStepIndex: int, totalSteps: int}
let progress: internalState => derivedProgress
