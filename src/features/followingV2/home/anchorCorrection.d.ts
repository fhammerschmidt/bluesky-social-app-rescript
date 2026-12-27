export const ANCHOR_CORRECTION_TOLERANCE: number
export type AnchorCorrectionState = {
  shift: number | null
  offsetY: number | null
  contentHeight: number | null
}
export const INITIAL_ANCHOR_CORRECTION_STATE: AnchorCorrectionState
export type ScrollEventKind = 'beginDrag' | 'scroll' | 'endDrag' | 'momentumEnd'
export function anchorCorrection(change: {
  contentChange: number
  offsetChange: number
}): number
export function absorbAnchorCorrection(
  state: AnchorCorrectionState,
  kind: ScrollEventKind,
  event: {
    contentOffset: {y: number}
    contentSize: {height: number}
    velocity?: {y: number}
  },
): {state: AnchorCorrectionState; offsetY: number}
