import {type ComponentType} from 'react'

import {
  type CommonNavigatorParams,
  type NativeStackScreenProps,
} from '#/lib/routes/types'
type Props = NativeStackScreenProps<
  CommonNavigatorParams,
  'FindContactsSettings'
>
export const FindContactsSettingsScreen: ComponentType<Props>
export const make: typeof FindContactsSettingsScreen
