import {type ReactElement} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'

type Props = {
  control: DialogControlProps
  status: app.bsky.actor.defs.StatusView
}
export function GoLiveDisabledDialog(props: Props): ReactElement
export function DialogInner(props: Props): ReactElement
