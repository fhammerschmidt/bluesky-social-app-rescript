import {type Action, type State} from '../contactsFlowState'

export function VerifyNumber(props: {
  state: Extract<State, {step: '2: verify number'}>
  dispatch: React.ActionDispatch<[Action]>
  context: 'Onboarding' | 'Standalone'
  onSkip: () => void
}): React.JSX.Element
