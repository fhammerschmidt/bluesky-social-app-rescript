import {type ComponentType} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
type Props = {
  starterPack: app.bsky.graph.defs.StarterPackView
  link?: string
  imageLoaded?: boolean
  qrDialogControl: DialogControlProps
  control: DialogControlProps
}
export const ShareDialog: ComponentType<Props>
export const make: typeof ShareDialog
