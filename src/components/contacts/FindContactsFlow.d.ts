import {type Action, type State} from './contactsFlowState'
export function FindContactsFlow(props: {
  state: State
  dispatch: React.ActionDispatch<[Action]>
  onBack?: () => void
  onCancel: () => void
  context: 'Onboarding' | 'Standalone'
}): React.ReactNode
