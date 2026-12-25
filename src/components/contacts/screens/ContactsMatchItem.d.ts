import {type ModerationOpts} from '@bsky/sdk/moderation'

import type * as bsky from '#/types/bsky'
import {type Contact} from '../contactsFlowState'

export function MatchItem(props: {
  profile: bsky.profile.AnyProfileView
  contact?: Contact
  moderationOpts?: ModerationOpts
  onRemoveSuggestion: (did: string) => void
  onFollow: () => void
}): React.ReactNode
