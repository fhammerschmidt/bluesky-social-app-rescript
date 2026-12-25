import {type ComponentType} from 'react'

import {
  type CommonNavigatorParams,
  type NativeStackScreenProps,
} from '#/lib/routes/types'
type Props = NativeStackScreenProps<CommonNavigatorParams, 'Settings'>
export const SettingsScreen: ComponentType<Props>
export const make: typeof SettingsScreen
