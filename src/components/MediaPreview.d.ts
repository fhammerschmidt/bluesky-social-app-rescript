import {type StyleProp, type ViewStyle} from 'react-native'

import {type app} from '#/lexicons'

export function Embed(props: {
  embed: app.bsky.feed.defs.PostView['embed']
  style?: StyleProp<ViewStyle>
  peekable?: boolean
}): React.JSX.Element | null
export function Outer(props: {
  children?: React.ReactNode
  style?: StyleProp<ViewStyle>
}): React.JSX.Element
export function ImageItem(props: {
  thumbnail?: string
  alt?: string
  children?: React.ReactNode
  maxWidth?: number
}): React.JSX.Element
export function GifItem(props: {
  thumbnail?: string
  alt?: string
}): React.JSX.Element
export function VideoItem(props: {
  thumbnail?: string
  alt?: string
}): React.JSX.Element
