import {type ComponentType} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type LinkProps} from '#/components/Link'
import {type app} from '#/lexicons'
import {type ThemeColors} from './types'
type Common = {
  view: app.bsky.embed.external.ViewExternal
  preview?: boolean
  onPress?: () => void
  onLongPress?: () => void
  themeColors: ThemeColors
  onEmbedInteractionCallback?: () => void
}
export const PublicationCard: ComponentType<
  Common & {
    style?: StyleProp<ViewStyle>
    linkProps?: Pick<LinkProps, 'ref' | 'tabIndex' | 'onFocus'>
    hideSubscribe?: boolean
  }
>
export const PublicationFooter: ComponentType<
  Common & {interactedOuter?: boolean}
>
