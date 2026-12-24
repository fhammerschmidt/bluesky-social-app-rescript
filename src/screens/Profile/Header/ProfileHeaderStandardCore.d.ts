import {type ComponentType, type ReactElement} from 'react'
import {
  type ModerationDecision,
  type ModerationOpts,
} from '@bsky/sdk/moderation'
import {type RichText} from '@bsky/sdk/richtext'
import {type useLingui} from '@lingui/react'

import {type Shadow} from '#/state/cache/profile-shadow'
import {type app} from '#/lexicons'

export function useProfileHeaderCore(
  props: {
    profile: app.bsky.actor.defs.ProfileViewDetailed
    descriptionRT: RichText | null
    moderationOpts: ModerationOpts
    hideBackButton?: boolean
    isPlaceholderProfile?: boolean
  },
  buttons: ComponentType<{
    profile: Shadow<app.bsky.actor.defs.ProfileViewDetailed>
    moderation: ModerationDecision
    moderationOpts: ModerationOpts
    onFollow: () => void
    onUnfollow: () => void
  }>,
  unblockAccount: (
    queueUnblock: () => Promise<unknown>,
    translate: ReturnType<typeof useLingui>['_'],
  ) => Promise<void>,
): ReactElement
