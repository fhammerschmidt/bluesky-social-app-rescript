// Temporary TypeScript boundary until remaining callers move to ReScript.
export function isAnimatedGif(buffer: ArrayBuffer): {
  isGif: boolean
  isAnimated: boolean
  frames: number
}
