import {type ReactNode} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import type * as bsky from '#/types/bsky'

export function GroupChatProfileCard(props: {
  profile: bsky.profile.AnyProfileView
  moderationOpts: ModerationOpts
}): ReactNode
