import {type ForwardRefExoticComponent, type RefAttributes} from 'react'
export interface PlaceholderCanvasRef {
  capture: () => Promise<string | undefined>
}
export const PlaceholderCanvas: ForwardRefExoticComponent<
  RefAttributes<PlaceholderCanvasRef>
>
