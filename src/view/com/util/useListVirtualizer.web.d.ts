export type ListPlaceholder = {key: string; height: number; text: string}
export function useListVirtualizer(args: {
  enabled: boolean
  keys: string[]
  initialNumToRender?: number
  scrollRootRef: React.RefObject<HTMLElement | null> | null
  isActive: boolean
}): {
  start: number
  end: number
  topSpacerHeight: number
  bottomSpacerHeight: number
  placeholders:
    {before: ListPlaceholder[]; after: ListPlaceholder[]} | undefined
  markerRef: React.RefObject<HTMLElement | null>
  observeRow: ((key: string, node: HTMLElement | null) => void) | undefined
  getScrollOffsetForIndex: (index: number) => number | null
}
