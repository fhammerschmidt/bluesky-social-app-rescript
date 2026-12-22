export const playbackStartThresholdSeconds: 0.05
export const minPlaybackDurationSegmentMs: 250
export const maxPlaybackProgressGapMs: 2500
export const playbackDurationCheckpointMs: 30000
export const loopRestartWindowSeconds: 1.5
export const loopSeamWindowMs: 2000
export function hasPlaybackStarted(progressSeconds: number): boolean
export type PlaybackDurationEndReason =
  | 'paused'
  | 'deactivated'
  | 'backgrounded'
  | 'buffering'
  | 'checkpoint'
  | 'ended'
  | 'error'
  | 'unmounted'
  | 'looped'
  | 'muteChanged'
  | 'fullscreenChanged'
export type PlaybackDurationSegment = {
  playbackSessionId: string
  segmentIndex: number
  durationMs: number
  endReason: PlaybackDurationEndReason
  loop: number
}
export type PlaybackDurationTracker = {
  observeProgress(positionSeconds: number): void
  setActive(value: boolean): void
  setPlaying(value: boolean): void
  setForeground(value: boolean): void
  setBuffering(value: boolean): void
  flush(endReason: PlaybackDurationEndReason): void
  split(endReason: PlaybackDurationEndReason): void
  isHolding(): boolean
}
export function createPlaybackDurationTracker(options: {
  onSegment: (segment: PlaybackDurationSegment) => void
  onHoldResolved?: (looped: boolean) => void
  now?: () => number
  playbackSessionId?: string
  enabled?: boolean
}): PlaybackDurationTracker
