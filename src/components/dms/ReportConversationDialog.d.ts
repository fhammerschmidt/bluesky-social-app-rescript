import {type DialogControlProps} from '#/components/Dialog'
export function ReportConversationDialog(props: {
  control: DialogControlProps
  convoId: string
  did: string
  onAfterSubmit?: () => void
}): React.ReactNode
