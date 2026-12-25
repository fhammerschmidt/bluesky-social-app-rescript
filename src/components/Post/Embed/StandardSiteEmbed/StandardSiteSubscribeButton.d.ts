import {type ComponentType} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type LinkProps} from '#/components/Link'
import {type app} from '#/lexicons'
export const SubscribeButton: ComponentType<{
  view: app.bsky.embed.external.ViewExternal
  preview?: boolean
  style?: StyleProp<ViewStyle>
  linkProps?: Pick<LinkProps, 'tabIndex' | 'onFocus'>
  onEmbedInteractionCallback?: () => void
}>
export const make: typeof SubscribeButton
