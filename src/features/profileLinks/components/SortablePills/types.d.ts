/** One draggable pill: what sits in the row, and the copy that follows the finger. */
export type SortableItem = {
  key: string
  /** Read to screen readers as the thing being reordered. */
  label: string
  node: React.ReactNode
  ghost: React.ReactNode
}

export type SortablePillsProps = {
  items: SortableItem[]
  onReorder: (keys: string[]) => void
  onDragStateChange?: (dragging: boolean) => void
  /** Rendered after the pills, e.g. the "Add link" pill. Not draggable. */
  trailing?: React.ReactNode
}

/** Width of the strip at a pill's right end where a drag starts at once. */
export const GRIP_ZONE: 36

/** How long a press elsewhere on a pill is held before it turns into a drag. */
export const HOLD_MS: 250

/** Gap between pills, and between wrapped rows; the row uses `gap_sm`. */
export const GAP: 8
/** Key for the non-draggable trailing pill in the layout pass. */
export const TRAILING: '__trailing'

export type Size = {w: number; h: number}
export type Frame = {x: number; y: number; w: number; h: number}
export type Point = {x: number; y: number}

export function layoutFor(
  order: string[],
  sizes: Record<string, Size>,
  rowWidth: number,
  withTrailing: boolean,
): Record<string, Frame>
export function rowHeightFor(
  frames: Record<string, Frame>,
  sizes?: Record<string, Size>,
): number
export function isSameSet(a: string[], b: string[]): boolean
