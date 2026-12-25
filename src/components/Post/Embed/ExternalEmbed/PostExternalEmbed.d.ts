import {type ComponentType} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type app} from '#/lexicons'
export const ExternalEmbed: ComponentType<{
  link: app.bsky.embed.external.ViewExternal
  onOpen?: () => void
  post?: app.bsky.feed.defs.PostView
  style?: StyleProp<ViewStyle>
  hideAlt?: boolean
}>
export const make: typeof ExternalEmbed
