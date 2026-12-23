import {type ReactNode} from 'react'

import {type DialogControlProps} from '#/components/Dialog'

export function SendViaChatDialog(props: {
  control: DialogControlProps
  onSelectChat: (chatId: string) => void
}): ReactNode
