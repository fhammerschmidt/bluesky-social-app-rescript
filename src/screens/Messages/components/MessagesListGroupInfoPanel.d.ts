import {type ReactNode} from 'react'

import {type ConvoWithDetails} from '#/components/dms/util'

export function MessagesListGroupInfoPanel(props: {
  convo: Extract<ConvoWithDetails, {kind: 'group'}>
}): ReactNode
