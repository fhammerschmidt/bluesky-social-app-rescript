import {type Action, type State} from '../contactsFlowState'

export function ViewMatches(props: {
  state: Extract<State, {step: '4: view matches'}>
  dispatch: React.ActionDispatch<[Action]>
  context: 'Onboarding' | 'Standalone'
  onNext: () => void
}): React.ReactNode
