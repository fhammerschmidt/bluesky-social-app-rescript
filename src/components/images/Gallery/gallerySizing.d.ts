export const MIN_ASPECT_RATIO: number
export const MAX_ASPECT_RATIO: number
export function getAspectRatio(input?: {
  width?: number
  height?: number
}): number | undefined
export function getContentHeight(props: {
  isWithinChat: boolean
  isWithinQuote?: boolean
  gtPhone: boolean
  gtMobile: boolean
}): number
export function computeDims(props: {height: number; aspectRatio?: number}): {
  width: number
  height: number
  aspectRatio: number
  isCropped: boolean
}
