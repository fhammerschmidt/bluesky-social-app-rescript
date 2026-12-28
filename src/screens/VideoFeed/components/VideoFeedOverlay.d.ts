import type {ImageStyle} from 'react-native'
import type {NativeGesture} from 'react-native-gesture-handler'
import type {VideoPlayer} from 'expo-video'
import type {ModerationDecision} from '@bsky/sdk/moderation'
import type {ReactNode} from 'react'

import type {Shadow} from '#/state/cache/postShadow'
import type {app} from '#/lexicons'

export function Overlay(props: {
  player?: VideoPlayer
  post: Shadow<app.bsky.feed.defs.PostView>
  embed: app.bsky.embed.video.View
  active: boolean
  scrollGesture: NativeGesture
  moderation: ModerationDecision
}): ReactNode
export function VideoItemPlaceholder(props: {
  embed: app.bsky.embed.video.View
  style?: ImageStyle
  blur?: boolean
}): ReactNode
export function EndMessage(): ReactNode
