import {type ReactNode} from 'react'

import {type ChatInvitePreview} from '#/state/queries/join-links'

export function Root(props: {
  code: string
  initialPreview?: ChatInvitePreview
  currentConvoId?: string
  hasFixedHeight: boolean
  children: ReactNode
}): ReactNode
