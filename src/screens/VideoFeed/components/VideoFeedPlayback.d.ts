import type {VideoPlayer} from 'expo-video'
import type {ReactNode} from 'react'

import type {Shadow} from '#/state/cache/postShadow'
import type {app} from '#/lexicons'

export function VideoItemInner(props: {
  player: VideoPlayer
  embed: app.bsky.embed.video.View
  post: app.bsky.feed.defs.PostView
  active: boolean
}): ReactNode
export function PlayPauseTapArea(props: {
  player: VideoPlayer
  post: Shadow<app.bsky.feed.defs.PostView>
}): ReactNode
export function markUserStartedPlayback(player: VideoPlayer): void
export function isTallAspectRatio(
  ratio: app.bsky.embed.video.View['aspectRatio'],
): boolean
