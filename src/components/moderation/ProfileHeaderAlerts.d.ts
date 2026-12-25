import {type ComponentType} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
import {type ModerationDecision} from '@bsky/sdk/moderation'

import type * as bsky from '#/types/bsky'
export const ProfileHeaderAlerts: ComponentType<{
  moderation: ModerationDecision
  profile: bsky.profile.AnyProfileView
  style?: StyleProp<ViewStyle>
}>
export const make: typeof ProfileHeaderAlerts
