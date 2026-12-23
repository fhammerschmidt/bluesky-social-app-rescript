import type {ModerationOpts} from '@bsky/sdk/moderation'
import type {ReactElement} from 'react'

import type * as bsky from '#/types/bsky'
export function SearchProfileCard(props: {
  profile: bsky.profile.AnyProfileView
  moderationOpts: ModerationOpts
  onPress?: () => void
}): ReactElement
