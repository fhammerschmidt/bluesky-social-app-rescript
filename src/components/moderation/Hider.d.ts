import {type ComponentType, type PropsWithChildren, type ReactNode} from 'react'
import {type ModerationUI} from '@bsky/sdk/moderation'

import {type ModerationCauseDescription} from '#/lib/moderation/useModerationCauseDescription'
type Context = {
  isContentVisible: boolean
  setIsContentVisible: (show: boolean) => void
  info: ModerationCauseDescription
  showInfoDialog: () => void
  meta: {isNoPwi: boolean; allowOverride: boolean}
}
export function useHider(): Context
export const Outer: ComponentType<
  PropsWithChildren<{
    isContentVisibleInitialState?: boolean
    allowOverride?: boolean
    modui: ModerationUI | undefined
  }>
>
export const Content: ComponentType<{children: ReactNode}>
export const Mask: ComponentType<{children: ReactNode}>
