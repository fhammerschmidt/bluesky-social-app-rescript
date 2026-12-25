import {type Action, type State} from '../contactsFlowState'

export function GetContacts(props: {
  state: Extract<State, {step: '3: get contacts'}>
  dispatch: React.ActionDispatch<[Action]>
  context: 'Onboarding' | 'Standalone'
  onCancel: () => void
}): React.JSX.Element
