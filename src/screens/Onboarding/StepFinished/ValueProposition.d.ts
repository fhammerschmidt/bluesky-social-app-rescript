import {type OnboardingState} from '#/screens/Onboarding/state'

export function ValueProposition(props: {
  finishOnboarding: () => Promise<void>
  saving: boolean
  state: OnboardingState
}): React.ReactNode
