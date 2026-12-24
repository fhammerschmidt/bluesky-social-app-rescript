import {type JSX} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type LinkProps} from '#/components/Link'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

export function shouldShowKnownFollowers(
  knownFollowers?: app.bsky.actor.defs.KnownFollowers,
): boolean | undefined

export function KnownFollowers(props: {
  profile: bsky.profile.AnyProfileView
  moderationOpts: ModerationOpts
  onLinkPress?: LinkProps['onPress']
  minimal?: boolean
  showIfEmpty?: boolean
}): JSX.Element
