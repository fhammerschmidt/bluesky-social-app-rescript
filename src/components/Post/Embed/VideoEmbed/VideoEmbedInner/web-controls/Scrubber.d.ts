import {type ComponentType} from 'react'

export type Props = {
  duration: number
  currentTime: number
  onSeek: (time: number) => void
  onSeekEnd: () => void
  onSeekStart: () => void
  seekLeft: () => void
  seekRight: () => void
  togglePlayPause: () => void
  drawFocus: () => void
}
export const Scrubber: ComponentType<Props>
export const make: typeof Scrubber
