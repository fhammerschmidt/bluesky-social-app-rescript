import {type SharedValue} from 'react-native-reanimated'

import {type ImageSource} from '#/components/Lightbox/types'

export type LightboxMetricsContext = {
  layout: 'single' | 'grid' | 'carousel'
  postUri: string
  postAuthorDid: string
  feedDescriptor?: string
}

export type Lightbox = {
  id: string
  images: ImageSource[]
  index: number
  // Set for post photo embeds so the lightbox can emit post:photoEmbed:lightboxSwipe.
  // Left unset for non-post contexts (e.g. profile avatar/banner lightbox).
  metricsContext?: LightboxMetricsContext
  /**
   * Called as the user pages through the images, so the source can keep the
   * matching thumbnail in view (e.g. by scrolling a carousel) for when the
   * lightbox closes.
   */
  onIndexChange?: (index: number) => void
}

export function Provider(props: React.PropsWithChildren<{}>): React.JSX.Element
export function useLightbox(): {activeLightbox: Lightbox | null}
export function useLightboxControls(): {
  openLightbox: (lightbox: Omit<Lightbox, 'id'>) => void
  closeLightbox: () => boolean
}
export function useLightboxIsOpenSharedValue(): SharedValue<boolean> | null
