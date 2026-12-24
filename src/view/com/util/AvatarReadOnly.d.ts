import {type ImageStyle, type StyleProp, type ViewStyle} from 'react-native'
import {type ModerationUI} from '@bsky/sdk/moderation'

import {type UserAvatarType} from './UserAvatar'
interface BaseUserAvatarProps {
  type?: UserAvatarType
  shape?: 'circle' | 'square'
  size: number
  avatar?: string | null
  live?: boolean
  hideLiveBadge?: boolean
}

interface UserAvatarProps extends BaseUserAvatarProps {
  type: UserAvatarType
  moderation?: ModerationUI
  usePlainRNImage?: boolean
  noBorder?: boolean
  onLoad?: () => void
  style?: StyleProp<ViewStyle>
  extraAviStyle?: ImageStyle
}

export const DefaultAvatar: React.MemoExoticComponent<
  React.ComponentType<{
    type: UserAvatarType
    shape?: 'square' | 'circle'
    size: number
  }>
>
export const UserAvatar: React.MemoExoticComponent<
  React.ComponentType<UserAvatarProps>
>
