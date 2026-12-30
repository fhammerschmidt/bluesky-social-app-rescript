import {type ComponentType, type Ref} from 'react'

import {type GifViewProps} from './GifView.types'

export interface GifView {
  playAsync(): Promise<void>
  pauseAsync(): Promise<void>
  toggleAsync(): Promise<void>
}

export const GifView: ComponentType<GifViewProps & {ref?: Ref<GifView>}> & {
  prefetchAsync(sources: string[]): Promise<void>
}
