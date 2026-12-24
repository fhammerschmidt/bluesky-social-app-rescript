import {type ReactElement} from 'react'

import {type app} from '#/lexicons'
export function ProfileHeaderLinks(props: {
  profile: app.bsky.actor.defs.ProfileViewDetailed
  hidden: boolean
  germButton?: ReactElement
}): ReactElement | null
