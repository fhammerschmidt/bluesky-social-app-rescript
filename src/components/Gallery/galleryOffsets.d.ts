export const ITEM_GAP: number
export function getOffsetForIndex(
  itemWidths: Map<number, number>,
  index: number,
): number
export function getIndexForOffset(
  itemWidths: Map<number, number>,
  offset: number,
  itemCount: number,
): number
export function getTotalWidth(
  itemWidths: Map<number, number>,
  itemCount: number,
): number
export function getMaxOffset(
  itemWidths: Map<number, number>,
  itemCount: number,
  viewportWidth: number,
): number
export function getRevealOffset(props: {
  itemWidths: Map<number, number>
  itemCount: number
  index: number
  viewportWidth: number
  currentOffset: number
}): number
