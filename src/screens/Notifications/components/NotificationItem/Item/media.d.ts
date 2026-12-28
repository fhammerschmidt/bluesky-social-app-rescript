import {type ReactNode} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type app} from '#/lexicons'
export function usePostMediaBlurred(post: app.bsky.feed.defs.PostView): boolean
export function getPostThumbnails(
  embed: app.bsky.feed.defs.PostView['embed'],
): {uri: string | undefined; alt: string; isPlayable: boolean}[]
export function InlineImages(props: {
  embed: app.bsky.feed.defs.PostView['embed']
  size: number
  blurred?: boolean
  style?: StyleProp<ViewStyle>
}): ReactNode
export function Card(props: {
  style?: StyleProp<ViewStyle>
  children: ReactNode
}): ReactNode
export function FeedCard(props: {
  generator: app.bsky.feed.defs.GeneratorView
}): ReactNode
