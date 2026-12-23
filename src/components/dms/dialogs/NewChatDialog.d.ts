import {type ReactNode} from 'react'

import {type DialogControlProps} from '#/components/Dialog'

export function NewChat(props: {
  control: DialogControlProps
  onNewChat: (chatId: string) => void
  startInGroupChat?: boolean
  onClose?: () => void
}): ReactNode
