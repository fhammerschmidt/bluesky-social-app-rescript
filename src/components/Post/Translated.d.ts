import {type ComponentType} from 'react'
import {type StyleProp, type TextStyle} from 'react-native'

import {type app} from '#/lexicons'
export type Props = {
  hideTranslateLink?: boolean
  post: app.bsky.feed.defs.PostView
  postTextStyle?: StyleProp<TextStyle>
}
export const TranslatedPost: ComponentType<Props>
export const make: ComponentType<Props>
