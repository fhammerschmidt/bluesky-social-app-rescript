import {type ComponentType} from 'react'

import {
  type CommonNavigatorParams,
  type NativeStackScreenProps,
} from '#/lib/routes/types'
import {type UsePreferencesQueryResponse} from '#/state/queries/preferences'
export const ModerationScreen: ComponentType<
  NativeStackScreenProps<CommonNavigatorParams, 'Moderation'>
>
export const ModerationScreenInner: ComponentType<{
  preferences: UsePreferencesQueryResponse
}>
export const make: typeof ModerationScreen
