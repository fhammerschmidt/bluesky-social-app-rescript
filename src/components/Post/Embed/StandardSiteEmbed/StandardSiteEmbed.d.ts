import {type ComponentType} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type app} from '#/lexicons'
export {PublicationCard, PublicationFooter} from './StandardSitePublicationCard'
export {SubscribeButton} from './StandardSiteSubscribeButton'
export const StandardSiteEmbed: ComponentType<{
  view: app.bsky.embed.external.ViewExternal
  preview?: boolean
  onEmbedInteractionCallback?: () => void
  style?: StyleProp<ViewStyle>
}>
export const make: typeof StandardSiteEmbed
