import {type StyleProp, type ViewStyle} from 'react-native'
import {type AnimatedRef} from 'react-native-reanimated'
import {type ImageStyle} from 'expo-image'

import {type Dimensions} from '#/lib/media/types'
import {type PostEmbedViewContext} from '#/components/Post/Embed/PostEmbedTypes'
import {type app} from '#/lexicons'

type EventFunction = (index: number) => void

interface Props {
  images: app.bsky.embed.images.ViewImage[]
  index: number
  onPress?: (
    index: number,
    containerRefs: AnimatedRef[],
    fetchedDims: (Dimensions | null)[],
  ) => void
  onLongPress?: EventFunction
  onPressIn?: EventFunction
  imageStyle?: StyleProp<ImageStyle>
  viewContext?: PostEmbedViewContext
  isWithinQuote?: boolean
  insetBorderStyle?: StyleProp<ViewStyle>
  containerRefs: AnimatedRef[]
  thumbDimsRef: React.RefObject<(Dimensions | null)[]>
}

export function GalleryItem(props: Props): React.JSX.Element
