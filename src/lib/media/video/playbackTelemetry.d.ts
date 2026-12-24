export type PlaybackSurface = 'feed' | 'immersiveFeed'
export type PlaybackTelemetry = {
  activated: (opts?: {preloaded?: boolean}) => void
  ready: () => void
  playing: () => void
  error: (e: unknown) => void
  deactivated: () => void
}
export function createPlaybackTelemetry(options: {
  surface: PlaybackSurface
  presentation: 'video' | 'gif'
}): PlaybackTelemetry
