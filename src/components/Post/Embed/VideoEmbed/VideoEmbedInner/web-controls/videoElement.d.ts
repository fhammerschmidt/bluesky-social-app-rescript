import {type RefObject} from 'react'

type Result = {
  play: () => void
  pause: () => void
  togglePlayPause: () => void
  duration: number
  currentTime: number
  playing: boolean
  muted: boolean
  changeMuted: (newMuted: boolean | ((prev: boolean) => boolean)) => void
  buffering: boolean
  error: boolean
  canPlay: boolean
}

export function useVideoElement(ref: RefObject<HTMLVideoElement | null>): Result
