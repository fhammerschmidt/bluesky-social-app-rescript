import {type ReactNode} from 'react'

import {type ConvoWithDetails} from '#/components/dms/util'

export function MembersAndRequests(props: {
  convo: Extract<ConvoWithDetails, {kind: 'group'}>
  requestCount: number
  hasMoreRequests: boolean
  isOwner: boolean
}): ReactNode
