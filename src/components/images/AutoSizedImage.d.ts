import {type AnimatedRef} from 'react-native-reanimated'

import {type Dimensions} from '#/lib/media/types'
import {type app} from '#/lexicons'

export function ConstrainedImage(props: {
  aspectRatio: number
  fullBleed?: boolean
  minMobileAspectRatio?: number
  /**
   * Whether to fill the box with a placeholder colour behind `children`.
   * Turn this off if the children paint their own.
   */
  showPlaceholder?: boolean
  children: React.ReactNode
}): React.JSX.Element

export function AutoSizedImage(props: {
  image: app.bsky.embed.images.ViewImage
  crop?: 'none' | 'square' | 'constrained'
  onPress?: (containerRef: AnimatedRef, fetchedDims: Dimensions | null) => void
  onLongPress?: () => void
  onPressIn?: () => void
  /** Fires once with the internal container ref so a parent can drive its
   *  own lightbox-return animation without waiting for an `onPress`. */
  onContainerRef?: (ref: AnimatedRef) => void
  /** Fires when the underlying image reports its natural dimensions. */
  onDimsChange?: (dims: Dimensions) => void
}): React.JSX.Element
