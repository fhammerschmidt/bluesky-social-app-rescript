import {type Action, type State} from '../contactsFlowState'

export function PhoneInput(props: {
  state: Extract<State, {step: '1: phone input'}>
  dispatch: React.ActionDispatch<[Action]>
  context: 'Onboarding' | 'Standalone'
  onSkip: () => void
}): React.JSX.Element
