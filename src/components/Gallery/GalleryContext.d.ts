import {type Context} from 'react'

type GalleryState = {
  label: string
  itemKeys: string[]
  activeIndex: number
  endIndex: number
  revealIndex: (index: number) => void
}
export const GalleryContext: Context<GalleryState | null>
export function useGalleryContext(): GalleryState
