import {type ComponentType, type ReactNode} from 'react'
import {
  type GestureResponderEvent,
  type StyleProp,
  type TextStyle,
  type ViewStyle,
} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type TextStyleProp, type ViewStyleProp} from '#/alf'
import {type ButtonProps} from '#/components/Button'
import {type LinkProps} from '#/components/Link'
import {type Metrics} from '#/analytics'
import type * as bsky from '#/types/bsky'

type Profile = bsky.profile.AnyProfileView
type ModeratedProfile = {profile: Profile; moderationOpts: ModerationOpts}
type CardProps = ModeratedProfile & {
  logContext?: 'ProfileCard' | 'StarterPackProfilesList'
  position?: number
  contextProfileDid?: string
}
export const Default: ComponentType<
  CardProps & {testID?: string; onPress?: (e: GestureResponderEvent) => void}
>
export const Card: ComponentType<CardProps>
export const Outer: ComponentType<{children: ReactNode | ReactNode[]}>
export const Header: ComponentType<{children: ReactNode | ReactNode[]}>
export const Link: ComponentType<
  {profile: Profile} & Omit<LinkProps, 'to' | 'label'>
>
export const Avatar: ComponentType<
  ModeratedProfile & {
    onPress?: () => void
    disabledPreview?: boolean
    disableLink?: boolean
    liveOverride?: boolean
    size?: number
  }
>
export const AvatarPlaceholder: ComponentType<{size?: number}>
export const NameAndHandle: ComponentType<ModeratedProfile & {inline?: boolean}>
export const Name: ComponentType<
  ModeratedProfile & {
    style?: StyleProp<ViewStyle>
    textStyle?: StyleProp<TextStyle>
  }
>
export const Handle: ComponentType<{
  profile: Profile
  textStyle?: StyleProp<TextStyle>
}>
export const NameAndHandlePlaceholder: ComponentType<{}>
export const NamePlaceholder: ComponentType<ViewStyleProp>
export const Description: ComponentType<
  {profile: Profile; numberOfLines?: number} & TextStyleProp
>
export const DescriptionPlaceholder: ComponentType<{numberOfLines?: number}>
export type FollowButtonProps = ModeratedProfile & {
  logContext: Metrics['profile:follow']['logContext'] &
    Metrics['profile:unfollow']['logContext']
  colorInverted?: boolean
  onFollow?: () => void
  withIcon?: boolean
  position?: number
  contextProfileDid?: string
} & Partial<ButtonProps>
export const FollowButton: ComponentType<FollowButtonProps>
export const FollowButtonInner: ComponentType<FollowButtonProps>
export const FollowButtonPlaceholder: ComponentType<ViewStyleProp>
export const Labels: ComponentType<ModeratedProfile>
