import {type ImageStyle, type StyleProp, type ViewStyle} from 'react-native'
import {type ModerationUI} from '@bsky/sdk/moderation'

import {type PickerImage} from '#/lib/media/pickerShared'
import type * as bsky from '#/types/bsky'
export type UserAvatarType = 'user' | 'algo' | 'list' | 'labeler'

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

interface EditableUserAvatarProps extends BaseUserAvatarProps {
  onSelectNewAvatar: (img: PickerImage | null) => void
}

interface PreviewableUserAvatarProps extends BaseUserAvatarProps {
  moderation?: ModerationUI
  profile: bsky.profile.AnyProfileView
  disableHoverCard?: boolean
  disableNavigation?: boolean
  disableLink?: boolean
  onBeforePress?: () => void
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
export const EditableUserAvatar: React.MemoExoticComponent<
  React.ComponentType<EditableUserAvatarProps>
>
export const PreviewableUserAvatar: React.MemoExoticComponent<
  React.ComponentType<PreviewableUserAvatarProps>
>
