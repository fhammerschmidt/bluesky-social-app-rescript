import {type Context} from 'react'
export const SuppressHoverContext: Context<(suppressed: boolean) => void>
export function useSuppressHover(): (suppressed: boolean) => void
export function useRowHover(): {
  hover: boolean
  setSuppressed: (suppressed: boolean) => void
  hoverProps: {onPointerEnter: () => void; onPointerLeave: () => void}
}
