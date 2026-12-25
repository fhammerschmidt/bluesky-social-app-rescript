import {type ComponentType} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type app} from '#/lexicons'
export const AtCard: ComponentType<{
  view: app.bsky.embed.external.ViewExternal
  authorDid?: string
  preview?: boolean
  onEmbedInteractionCallback?: () => void
  style?: StyleProp<ViewStyle>
}>
export const make: typeof AtCard
