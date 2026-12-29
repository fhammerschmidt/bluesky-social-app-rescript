import {type Theme} from '#/alf'
import {type TooltipColor} from '#/components/Tooltip'
export const bubbleMaxWidth: number
export const arrowSize: number
export const arrowHalfSize: number
export const minEdgeSpace: number
export function getTooltipStyle(
  theme: Theme,
  color: TooltipColor,
): {
  surface: string
  text: string
  border: {color: string | undefined; width: number}
}
