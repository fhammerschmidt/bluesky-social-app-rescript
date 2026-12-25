import {type ComponentType} from 'react'

import {type Lightbox} from '../lightboxState'

export type Props = {
  lightbox: Lightbox | null
  onRequestClose: () => void
  onPressSave: (uri: string) => void
  onPressShare: (uri: string) => void
}
export const make: ComponentType<Props>
