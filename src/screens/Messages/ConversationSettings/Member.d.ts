import {type JSX} from 'react'

import {
  type ConvoWithDetails,
  type GroupConvoMember,
} from '#/components/dms/util'
export function Member(props: {
  convo: ConvoWithDetails
  profile: GroupConvoMember
  status: 'owner' | 'standard'
  isOwner: boolean
}): JSX.Element
export function MemberPlaceholder(): JSX.Element
