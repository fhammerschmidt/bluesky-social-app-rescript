import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type chat} from '#/lexicons'
import type * as bsky from '#/types/bsky'
export function ActionsWrapper(props: {
  message: chat.bsky.convo.defs.MessageView
  isFromSelf: boolean
  senderProfile?: bsky.profile.AnyProfileView
  moderationOpts: ModerationOpts | undefined
  children: React.ReactNode
}): React.ReactNode
