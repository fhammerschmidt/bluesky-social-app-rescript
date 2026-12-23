import {type ReactNode} from 'react'

import {type ConvoWithDetails} from '#/components/dms/util'

export function AddMembersLink(props: {
  convo: Extract<ConvoWithDetails, {kind: 'group'}>
  disabled?: boolean
}): ReactNode
