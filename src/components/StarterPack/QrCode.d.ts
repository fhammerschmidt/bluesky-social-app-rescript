import {type ComponentType, type Ref} from 'react'
import {type ViewShotRef} from 'react-native-view-shot'

import {type app} from '#/lexicons'
type Props = {
  starterPack: app.bsky.graph.defs.StarterPackView
  link: string
  ref: Ref<ViewShotRef>
}
export const QrCode: ComponentType<Props>
export const QrCodeInner: ComponentType<{link: string}>
export const make: typeof QrCode
