import {type ComponentType} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
type Props = {
  starterPack: app.bsky.graph.defs.StarterPackView
  link?: string
  control: DialogControlProps
}
export const QrCodeDialog: ComponentType<Props>
export const make: typeof QrCodeDialog
