import {type ReactElement} from 'react'

import {type Shadow} from '#/state/cache/types'
import {type app} from '#/lexicons'
export function ProfileHeaderMetrics(props: {
  profile: Shadow<app.bsky.actor.defs.ProfileViewDetailed>
}): ReactElement
