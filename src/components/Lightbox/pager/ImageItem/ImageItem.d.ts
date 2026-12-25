import {type ComponentType} from 'react'
import {type PanGesture} from 'react-native-gesture-handler'
import {type SharedValue} from 'react-native-reanimated'

import {
  type Dimensions,
  type ImageSource,
  type LightboxTransforms,
} from '../../types'

type Props = {
  imageSrc: ImageSource
  onRequestClose: () => void
  onTap: () => void
  onZoom: (scaled: boolean) => void
  onLoad: (dims: Dimensions) => void
  isScrollViewBeingDragged: boolean
  showControls: boolean
  measureSafeArea: () => {x: number; y: number; width: number; height: number}
  imageAspect: number | undefined
  imageDimensions: Dimensions | undefined
  dismissSwipePan: PanGesture
  transforms: Readonly<SharedValue<LightboxTransforms>>
}
export const make: ComponentType<Props>
