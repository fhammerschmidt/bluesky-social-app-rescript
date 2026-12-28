import {type ReactNode} from 'react'
import {type StyleProp, type TextStyle} from 'react-native'

import {type app} from '#/lexicons'
export function PostPreview(props: {
  post: app.bsky.feed.defs.PostView
  style?: StyleProp<TextStyle>
}): ReactNode
export function ViewAllLink(props: {href: string; label: string}): ReactNode
