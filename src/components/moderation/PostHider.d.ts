import {type ComponentProps, type ComponentType} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
import {type ModerationUI} from '@bsky/sdk/moderation'

import {type Link} from '#/view/com/util/LegacyLink'
import {type app} from '#/lexicons'
interface Props extends ComponentProps<typeof Link> {
  disabled: boolean
  iconSize: number
  iconStyles: StyleProp<ViewStyle>
  modui: ModerationUI
  profile: app.bsky.actor.defs.ProfileViewBasic
  interpretFilterAsBlur?: boolean
  hiderStyle?: StyleProp<ViewStyle>
}
export const PostHider: ComponentType<Props>
export const make: typeof PostHider
