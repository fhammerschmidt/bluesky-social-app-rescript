type persisted = {step: string}
type state = {step: string, isActive: bool, isComplete: bool}

@tag("type")
type action =
  | @as("set") Set({step: string})
  | @as("next") Next({currentStep?: string})
  | @as("start") Start({})
  | @as("finish") Finish({})
  | @as("skip") Skip({})

type steps = {
  @as("Welcome") welcome: [#Welcome],
  @as("RecommendedFeeds") recommendedFeeds: [#RecommendedFeeds],
  @as("RecommendedFollows") recommendedFollows: [#RecommendedFollows],
  @as("Home") home: [#Home],
}

let \"OnboardingScreenSteps" = {
  welcome: #Welcome,
  recommendedFeeds: #RecommendedFeeds,
  recommendedFollows: #RecommendedFollows,
  home: #Home,
}

@module("#/state/persisted") @scope("defaults") external defaultOnboarding: persisted = "onboarding"
@module("#/state/persisted") external getOnboarding: [#onboarding] => persisted = "get"
@module("#/state/persisted") external writeOnboarding: ([#onboarding], persisted) => unit = "write"

@module("#/state/persisted")
external onOnboarding: ([#onboarding], persisted => unit) => unit => unit = "onUpdate"

let compute = ({step}: persisted) => {
  step,
  isActive: step !== "Home",
  isComplete: step === "Home",
}

let stateContext = React.createContext(compute(defaultOnboarding))
ReactState.setContextDisplayName(stateContext, "OnboardingStateContext")
let dispatchContext = React.createContext((_: action) => ())
ReactState.setContextDisplayName(dispatchContext, "OnboardingDispatchContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module DispatchProvider = {
  let make = React.Context.provider(dispatchContext)
}

let updateStep = step => {
  writeOnboarding(#onboarding, {step: step})
  compute({step: step})
}

let reducer = (state: state, action: action) =>
  switch action {
  | Set({step}) =>
    switch step {
    | "Welcome" | "RecommendedFeeds" | "RecommendedFollows" | "Home" => updateStep(step)
    | _ => state
    }
  | Next({?currentStep}) =>
    let currentStep = switch currentStep {
    | Some(step) if step !== "" => step
    | _ => state.step
    }
    let nextStep = switch currentStep {
    | "Welcome" => "RecommendedFeeds"
    | "RecommendedFeeds" => "RecommendedFollows"
    | _ => "Home"
    }
    updateStep(nextStep)
  | Start(_) => updateStep("Welcome")
  | Finish(_) | Skip(_) => updateStep("Home")
  }

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (state, dispatch) = React.useReducer(reducer, compute(getOnboarding(#onboarding)))
  React.useEffect2(() => Some(
    onOnboarding(#onboarding, next => {
      if state.step !== next.step {
        dispatch(Set({step: next.step}))
      }
    }),
  ), (state, dispatch))
  <StateProvider value=state>
    <DispatchProvider value=dispatch>{children->Option.getOr(React.null)}</DispatchProvider>
  </StateProvider>
}

let \"Provider" = make
let useOnboardingState = () => React.useContext(stateContext)
let useOnboardingDispatch = () => React.useContext(dispatchContext)
let isOnboardingActive = () => compute(getOnboarding(#onboarding)).isActive
