import {type SourceLoadEventPayload} from 'expo-video'
import {type AtUriString} from '@atproto/syntax'

import {type app} from '#/lexicons'
import {
  type PlaybackDurationEndReason,
  type PlaybackDurationSegment,
} from './videoAnalytics'
export type VideoWatchContext = 'embed' | 'immersiveFeed'
export type VideoFeedFeedbackAttribution = {
  item: AtUriString
  feedContext?: string
  reqId?: string
}
export type VideoWatchMode = {
  muted: boolean
  fullscreen: boolean
  autoplay: boolean
}
export type VideoWatchPayload = VideoWatchMode & {
  type: 'videoWatch'
  durationMs: number
  videoDurationMs?: number
  playbackSessionId: string
  segmentIndex: number
  loop: number
  context: VideoWatchContext
  endReason: PlaybackDurationEndReason
}
export type VideoWatchInteraction = app.bsky.feed.defs.Interaction & {
  item: AtUriString
  event: 'app.bsky.feed.defs#interactionUnspecced'
  payload: VideoWatchPayload
}
export function isVideoWatchInteraction(
  interaction: app.bsky.feed.defs.Interaction,
): interaction is VideoWatchInteraction
export function toVideoDurationMs(
  seconds: number | undefined,
): number | undefined
export function buildVideoWatchInteraction(options: {
  attribution: VideoFeedFeedbackAttribution
  segment: PlaybackDurationSegment
  mode: VideoWatchMode
  context: VideoWatchContext
  videoDurationSeconds?: number
}): VideoWatchInteraction
export function getSourceLoadDurationSeconds(
  load: Pick<SourceLoadEventPayload, 'videoSource' | 'duration'>,
  playlist: string,
): number | undefined
export function isFinalVideoWatchSegment(
  interaction: VideoWatchInteraction,
): boolean
export function getVideoMediaKey(options: {
  postUri?: string
  playlist: string
}): string
export type VideoWatchBinding = {
  attribution?: VideoFeedFeedbackAttribution
  sendVideoWatch?: (interaction: VideoWatchInteraction) => void
}
export function sendVideoWatchSegment(options: {
  binding: VideoWatchBinding
  segment: PlaybackDurationSegment
  mode: VideoWatchMode
  context: VideoWatchContext
  videoDurationSeconds?: number
}): void
export function createBoundPlaybackDurationTracker(options: {
  binding: VideoWatchBinding
  mode: VideoWatchMode
  onSegment: (
    segment: PlaybackDurationSegment,
    binding: VideoWatchBinding,
    mode: VideoWatchMode,
  ) => void
  enabled: boolean
  now?: () => number
}): {
  observeProgress(positionSeconds: number): void
  setActive(value: boolean): void
  setPlaying(value: boolean): void
  setForeground(value: boolean): void
  setBuffering(value: boolean): void
  setMode(mode: Partial<VideoWatchMode>): void
  flush(endReason: PlaybackDurationEndReason): void
  rebind(next: VideoWatchBinding): void
}
