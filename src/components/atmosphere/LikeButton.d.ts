import {type ReactNode} from 'react'

import {type AtmosphereFirstActionSubject} from '#/components/atmosphere/dialogs/AtmosphereFirstActionWelcomeDialog'
import {type app} from '#/lexicons'

export function LikeButton(
  props: Exclude<AtmosphereFirstActionSubject, {kind: 'subscribe'}> & {
    testID?: string
    leadingProfiles?: app.bsky.actor.defs.ProfileViewBasic[]
  },
): ReactNode
