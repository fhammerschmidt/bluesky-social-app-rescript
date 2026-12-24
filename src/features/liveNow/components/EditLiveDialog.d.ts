import {type ReactElement} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'

export function EditLiveDialog(props: {
  control: DialogControlProps
  status: app.bsky.actor.defs.StatusView
  embed: app.bsky.embed.external.View
}): ReactElement
