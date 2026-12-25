import {type Action, type State} from '#/components/contacts/contactsFlowState'
export function StepFindContacts(props: {
  flowState: State
  flowDispatch: React.ActionDispatch<[Action]>
}): React.ReactNode
