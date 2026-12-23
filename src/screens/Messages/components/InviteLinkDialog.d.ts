import {type ReactNode} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type DialogOuterProps} from '#/components/Dialog'
import {
  type ConvoWithDetails,
  type GroupConvoMember,
} from '#/components/dms/util'

export function InviteLinkDialog(props: {
  convo: Extract<ConvoWithDetails, {kind: 'group'}>
  control: DialogOuterProps['control']
  owner: GroupConvoMember
  isOwner: boolean
  moderationOpts: ModerationOpts
}): ReactNode
