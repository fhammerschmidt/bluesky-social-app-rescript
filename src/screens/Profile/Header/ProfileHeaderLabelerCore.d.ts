import {type ComponentType, type ReactElement} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {type RichText} from '@bsky/sdk/richtext'
import {type useLingui} from '@lingui/react'

import {type useHaptics} from '#/lib/haptics/Haptics'
import {type Shadow} from '#/state/cache/types'
import {
  type useLikeMutation,
  type useUnlikeMutation,
} from '#/state/queries/like'
import {type useAnalytics} from '#/analytics'
import {type app} from '#/lexicons'

type Profile = app.bsky.actor.defs.ProfileViewDetailed
type Labeler = app.bsky.labeler.defs.LabelerViewDetailed

export function useProfileLabelerCore(
  props: {
    profile: Profile
    labeler: Labeler
    descriptionRT: RichText | null
    moderationOpts: ModerationOpts
    hideBackButton?: boolean
    isPlaceholderProfile?: boolean
  },
  buttons: ComponentType<{profile: Shadow<Profile>}>,
  toggleLiked: (
    ax: ReturnType<typeof useAnalytics>,
    labeler: Labeler,
    haptics: ReturnType<typeof useHaptics>,
    likeUri: string,
    unlikeMod: ReturnType<typeof useUnlikeMutation>['mutateAsync'],
    likeMod: ReturnType<typeof useLikeMutation>['mutateAsync'],
    setLikeCount: (update: (count: number) => number) => void,
    setLikeUri: (uri: string) => void,
    translate: ReturnType<typeof useLingui>['_'],
  ) => Promise<void>,
): ReactElement
