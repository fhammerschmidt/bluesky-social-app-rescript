import {type ComponentType, type ReactNode} from 'react'
import {type ModerationCause} from '@bsky/sdk/moderation'

import {type ViewStyleProp} from '#/alf'
export type AppModerationCause =
  | ModerationCause
  | {
      type: 'reply-hidden'
      source: {type: 'user'; did: string}
      priority: 6
      downgraded?: boolean
    }
export type CommonProps = {size?: 'sm' | 'lg'}
export type LabelProps = {
  cause: AppModerationCause
  disableDetailsDialog?: boolean
  noBg?: boolean
} & CommonProps
export type LabelBaseProps = {
  label: string
  cta?: string
  onPress: () => void
  disabled?: boolean
  noBg?: boolean
  icon?: ReactNode
} & CommonProps
export const Row: ComponentType<
  {children: ReactNode | ReactNode[]} & CommonProps & ViewStyleProp
>
export const Label: ComponentType<LabelProps>
export const LabelBase: ComponentType<LabelBaseProps>
export const FollowsYou: ComponentType<CommonProps>
export const MutedOnlyReposts: ComponentType<CommonProps>
