import {type ReactNode} from 'react'

import {type ConvoWithDetails} from '#/components/dms/util'

export function MessagesListInfoPanel(props: {
  convo: Extract<ConvoWithDetails, {kind: 'direct'}>
}): ReactNode
