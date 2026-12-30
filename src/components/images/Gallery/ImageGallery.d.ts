import {type AnimatedRef} from 'react-native-reanimated'

import {type Dimensions} from '#/lib/media/types'
import {type PostEmbedViewContext} from '#/components/Post/Embed/PostEmbedTypes'
import {type app} from '#/lexicons'

export {MAX_ASPECT_RATIO, MIN_ASPECT_RATIO} from './gallerySizing'
export {
  Bleed as GalleryBleed,
  useGalleryBleed,
} from '#/components/Gallery/GenericGallery'

interface GalleryProps {
  images: app.bsky.embed.images.ViewImage[]
  onPress?: (
    index: number,
    containerRefs: AnimatedRef[],
    fetchedDims: (Dimensions | null)[],
    onIndexChange?: (index: number) => void,
  ) => void
  onPressIn?: (index: number) => void
  viewContext?: PostEmbedViewContext
  isWithinQuote?: boolean
  metricsPostContext?: {
    postUri: string
    postAuthorDid: string
    feedDescriptor?: string
  }
}

export function Gallery(props: GalleryProps): React.JSX.Element
