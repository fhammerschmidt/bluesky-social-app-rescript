import {type ReactElement} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

type Props = {
  status: app.bsky.actor.defs.StatusView
  profile: bsky.profile.AnyProfileView
  embed: app.bsky.embed.external.View
}

export function LiveStatusDialog(
  props: Props & {control: DialogControlProps},
): ReactElement
export function LiveStatus(
  props: Props & {padding?: 'lg' | 'xl'; onPressOpenProfile: () => void},
): ReactElement
