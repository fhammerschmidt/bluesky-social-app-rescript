import {type ComponentType} from 'react'

export type Props = {
  muted: boolean
  changeMuted: (muted: boolean | ((prev: boolean) => boolean)) => void
  hovered: boolean
  onHover: () => void
  onEndHover: () => void
  drawFocus: () => void
}
export const VolumeControl: ComponentType<Props>
export const make: typeof VolumeControl
