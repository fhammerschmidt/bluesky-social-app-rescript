import {type StyleProp, type ViewStyle} from 'react-native'
import {type AnimatedRef} from 'react-native-reanimated'

import {type Dimensions} from '#/components/Lightbox/types'
import {type PostEmbedViewContext} from '#/components/Post/Embed/PostEmbedTypes'
import {type app} from '#/lexicons'

interface ImageLayoutGridProps {
  images: app.bsky.embed.images.ViewImage[]
  onPress?: (
    index: number,
    containerRefs: AnimatedRef[],
    fetchedDims: (Dimensions | null)[],
  ) => void
  onLongPress?: (index: number) => void
  onPressIn?: (index: number) => void
  style?: StyleProp<ViewStyle>
  viewContext?: PostEmbedViewContext
  isWithinQuote?: boolean
}

export function ImageLayoutGrid(props: ImageLayoutGridProps): React.JSX.Element
