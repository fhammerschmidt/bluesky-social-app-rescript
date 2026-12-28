import {type ComponentType, type ReactNode} from 'react'

import {type Props as SVGIconProps} from '#/components/icons/common'
import type * as bsky from '#/types/bsky'
export type BadgeTone = 'follow' | 'conversation' | 'activity' | 'neutral'
export type Glyph =
  | 'like'
  | 'repost'
  | 'likeViaRepost'
  | 'repostViaRepost'
  | 'follow'
  | 'activity'
export const AVATAR_SIZE: number
export function Avatar(props: {
  profile: bsky.profile.AnyProfileView
  icon?: ComponentType<SVGIconProps>
  tone?: BadgeTone
}): ReactNode
export function Icon(props: {glyph: Glyph}): ReactNode
export function AvatarSkeleton(): ReactNode
export function IconSkeleton(): ReactNode
