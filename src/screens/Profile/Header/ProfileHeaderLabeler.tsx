import {memo} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {type RichText as RichTextAPI} from '@bsky/sdk/richtext'
import {msg} from '@lingui/core/macro'
import {type useLingui} from '@lingui/react'

import {type useHaptics} from '#/lib/haptics/Haptics'
import {type Shadow} from '#/state/cache/types'
import {type useLabelerSubscriptionMutation} from '#/state/queries/labeler'
import {
  type useLikeMutation,
  type useUnlikeMutation,
} from '#/state/queries/like'
import {type useDialogControl} from '#/components/Dialog'
import * as Toast from '#/components/Toast'
import {type useAnalytics} from '#/analytics'
import {type app} from '#/lexicons'
import {useLabelerButtonsCore} from './ProfileHeaderLabelerButtons'
import {useProfileLabelerCore} from './ProfileHeaderLabelerCore'

interface Props {
  profile: app.bsky.actor.defs.ProfileViewDetailed
  labeler: app.bsky.labeler.defs.LabelerViewDetailed
  descriptionRT: RichTextAPI | null
  moderationOpts: ModerationOpts
  hideBackButton?: boolean
  isPlaceholderProfile?: boolean
}

async function toggleLabelerLiked(
  ax: ReturnType<typeof useAnalytics>,
  labeler: app.bsky.labeler.defs.LabelerViewDetailed,
  haptics: ReturnType<typeof useHaptics>,
  likeUri: string,
  unlikeMod: ReturnType<typeof useUnlikeMutation>['mutateAsync'],
  likeMod: ReturnType<typeof useLikeMutation>['mutateAsync'],
  setLikeCount: (update: (count: number) => number) => void,
  setLikeUri: (uri: string) => void,
  _: ReturnType<typeof useLingui>['_'],
) {
  if (!labeler) {
    return
  }
  try {
    haptics.tap()

    if (likeUri) {
      await unlikeMod({uri: likeUri})
      setLikeCount(c => c - 1)
      setLikeUri('')
    } else {
      const res = await likeMod({uri: labeler.uri, cid: labeler.cid})
      setLikeCount(c => c + 1)
      setLikeUri(res.uri)
    }
  } catch (e: any) {
    Toast.show(
      _(
        msg`There was an issue contacting the server, please check your internet connection and try again.`,
      ),
      {type: 'error'},
    )
    ax.logger.error(`Failed to toggle labeler like`, {message: e.message})
  }
}

let ProfileHeaderLabeler = (props: Props): React.ReactNode =>
  useProfileLabelerCore(props, HeaderLabelerButtons, toggleLabelerLiked)

ProfileHeaderLabeler = memo(ProfileHeaderLabeler)
export {ProfileHeaderLabeler}

export type LabelerButtonsProps = {
  profile: Shadow<app.bsky.actor.defs.ProfileViewDetailed>
  /** disable the subscribe button */
  minimal?: boolean
}

async function toggleLabelerSubscription(
  profile: LabelerButtonsProps['profile'],
  isSubscribed: boolean,
  haptics: ReturnType<typeof useHaptics>,
  toggleSubscription: ReturnType<
    typeof useLabelerSubscriptionMutation
  >['mutateAsync'],
  ax: ReturnType<typeof useAnalytics>,
  reset: () => void,
  cantSubscribePrompt: ReturnType<typeof useDialogControl>,
): Promise<void> {
  haptics.confirm()
  const subscribe = !isSubscribed
  const subscribeMetric = subscribe
    ? 'moderation:subscribedToLabeler'
    : 'moderation:unsubscribedFromLabeler'

  try {
    await toggleSubscription({
      did: profile.did,
      subscribe,
    })

    ax.metric(subscribeMetric, {})
  } catch (e: any) {
    reset()
    if (e.message === 'MAX_LABELERS') {
      cantSubscribePrompt.open()
      return
    }
    ax.logger.error(`Failed to subscribe to labeler`, {message: e.message})
  }
}

export function HeaderLabelerButtons(props: LabelerButtonsProps) {
  return useLabelerButtonsCore(props, toggleLabelerSubscription)
}
