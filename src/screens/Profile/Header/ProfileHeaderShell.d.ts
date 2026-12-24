import {type PropsWithChildren, type ReactElement} from 'react'
import {type ModerationDecision} from '@bsky/sdk/moderation'

import {type Shadow} from '#/state/cache/types'
import {type app} from '#/lexicons'
export function ProfileHeaderShell(
  props: PropsWithChildren<{
    profile: Shadow<app.bsky.actor.defs.ProfileViewDetailed>
    moderation: ModerationDecision
    hideBackButton?: boolean
    isPlaceholderProfile?: boolean
  }>,
): ReactElement
