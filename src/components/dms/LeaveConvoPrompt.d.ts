import {type DialogOuterProps} from '#/components/Dialog'
export function LeaveConvoPrompt(props: {
  control: DialogOuterProps['control']
  convoId: string
  currentScreen: 'list' | 'conversation'
  hasMessages?: boolean
}): React.ReactNode
