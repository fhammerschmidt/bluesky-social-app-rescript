import {type ComponentType} from 'react'
export const GifPresentationControls: ComponentType<{
  onPress: () => void
  isPlaying: boolean
  isLoading?: boolean
  altText?: string
}>
export const make: typeof GifPresentationControls
