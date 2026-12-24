import {type ReactElement} from 'react'
import {type ModerationDecision} from '@bsky/sdk/moderation'

import {type Shadow} from '#/state/cache/types'
import {type app} from '#/lexicons'
export function ProfileHeaderDisplayName(props: {
  profile: Shadow<app.bsky.actor.defs.ProfileViewDetailed>
  moderation: ModerationDecision
}): ReactElement
