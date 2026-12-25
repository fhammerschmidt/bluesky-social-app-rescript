import {type Contact} from '../contactsFlowState'

export function ContactItem(props: {
  contact: Contact
  context: 'Onboarding' | 'Standalone'
}): React.ReactNode
