import {type ModerationDecision} from '@bsky/sdk/moderation'

import type * as bsky from '#/types/bsky'
export function MessagesListBlockedFooter(props: {
  recipient: bsky.profile.AnyProfileView
  convoId: string
  moderation: ModerationDecision
  isGroup: boolean
}): React.ReactNode
