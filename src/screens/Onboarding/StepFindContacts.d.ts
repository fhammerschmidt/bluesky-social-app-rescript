import {type Action, type State} from '#/components/contacts/state'
export function StepFindContacts(props: {
  flowState: State
  flowDispatch: React.ActionDispatch<[Action]>
}): React.ReactNode
