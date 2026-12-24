import {memo} from 'react'
import {
  type ModerationDecision,
  type ModerationOpts,
} from '@bsky/sdk/moderation'
import {type RichText as RichTextAPI} from '@bsky/sdk/richtext'
import {msg} from '@lingui/core/macro'
import {type useLingui} from '@lingui/react'

import {sanitizeDisplayName} from '#/lib/strings/displayNames'
import {logger} from '#/logger'
import {type Shadow} from '#/state/cache/profile-shadow'
import * as Toast from '#/components/Toast'
import {type app} from '#/lexicons'
import {useHeaderStandardButtonsCore} from './ProfileHeaderStandardButtons'
import {useProfileHeaderCore} from './ProfileHeaderStandardCore'

interface Props {
  profile: app.bsky.actor.defs.ProfileViewDetailed
  descriptionRT: RichTextAPI | null
  moderationOpts: ModerationOpts
  hideBackButton?: boolean
  isPlaceholderProfile?: boolean
}

async function unblockProfileAccount(
  queueUnblock: () => Promise<unknown>,
  _: ReturnType<typeof useLingui>['_'],
) {
  try {
    await queueUnblock()
    Toast.show(_(msg({message: 'Account unblocked', context: 'toast'})))
  } catch (err) {
    const e = err as Error
    if (e?.name !== 'AbortError') {
      logger.error('Failed to unblock account', {message: e})
      Toast.show(_(msg`There was an issue! ${e.toString()}`), {type: 'error'})
    }
  }
}

let ProfileHeaderStandard = (props: Props): React.ReactNode =>
  useProfileHeaderCore(props, HeaderStandardButtons, unblockProfileAccount)

ProfileHeaderStandard = memo(ProfileHeaderStandard)
export {ProfileHeaderStandard}

export type HeaderStandardButtonsProps = {
  profile: Shadow<app.bsky.actor.defs.ProfileViewDetailed>
  moderation: ModerationDecision
  moderationOpts: ModerationOpts
  onFollow?: () => void
  onUnfollow?: () => void
  minimal?: boolean
}

async function followProfileAccount(
  queueFollow: () => Promise<unknown>,
  displayNameOrHandle: string,
  moderation: ModerationDecision,
  onFollow: (() => void) | undefined,
  _: ReturnType<typeof useLingui>['_'],
) {
  try {
    await queueFollow()
    if (onFollow) {
      onFollow()
    }
    Toast.show(
      _(
        msg`Following ${sanitizeDisplayName(
          displayNameOrHandle,
          moderation.ui('displayName'),
        )}`,
      ),
    )
  } catch (err) {
    const e = err as Error
    if (e?.name !== 'AbortError') {
      logger.error('Failed to follow', {message: String(e)})
      Toast.show(_(msg`There was an issue! ${e.toString()}`), {
        type: 'error',
      })
    }
  }
}

async function unfollowProfileAccount(
  queueUnfollow: () => Promise<unknown>,
  displayNameOrHandle: string,
  moderation: ModerationDecision,
  onUnfollow: (() => void) | undefined,
  _: ReturnType<typeof useLingui>['_'],
) {
  try {
    await queueUnfollow()
    if (onUnfollow) {
      onUnfollow()
    }
    Toast.show(
      _(
        msg`No longer following ${sanitizeDisplayName(
          displayNameOrHandle,
          moderation.ui('displayName'),
        )}`,
      ),
      {type: 'default'},
    )
  } catch (err) {
    const e = err as Error
    if (e?.name !== 'AbortError') {
      logger.error('Failed to unfollow', {message: String(e)})
      Toast.show(_(msg`There was an issue! ${e.toString()}`), {
        type: 'error',
      })
    }
  }
}

const actions = {
  follow: followProfileAccount,
  unfollow: unfollowProfileAccount,
  unblock: unblockProfileAccount,
}

export function HeaderStandardButtons(props: HeaderStandardButtonsProps) {
  return useHeaderStandardButtonsCore(props, actions)
}
