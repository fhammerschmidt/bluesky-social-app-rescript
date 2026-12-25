import {type ComponentType} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
import {type ModerationCause, type ModerationUI} from '@bsky/sdk/moderation'

import {type AppModerationCause} from '#/components/Pills'
import {type app} from '#/lexicons'
export const PostAlerts: ComponentType<{
  post?: app.bsky.feed.defs.PostView
  modui: ModerationUI
  view?: 'expanded' | 'compact'
  includeMute?: boolean
  style?: StyleProp<ViewStyle>
  additionalCauses?: ModerationCause[] | AppModerationCause[]
}>
export const make: typeof PostAlerts
