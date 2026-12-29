import {type PointerEvent} from 'react-native'
export function useCardHover(): {
  hovered: boolean
  hoverProps:
    | {
        onPointerEnter: (event: PointerEvent) => void
        onPointerLeave: () => void
      }
    | undefined
}
