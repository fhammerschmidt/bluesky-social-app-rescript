import {type ComponentType} from 'react'

import {
  type CommonNavigatorParams,
  type NativeStackScreenProps,
} from '#/lib/routes/types'
import {type Props as SVGIconProps} from '#/components/icons/common'
export function AppearanceSettingsScreen(
  props: NativeStackScreenProps<CommonNavigatorParams, 'AppearanceSettings'>,
): React.ReactNode
export function AppearanceToggleButtonGroup<T extends string>(props: {
  title: string
  description?: string
  icon: ComponentType<SVGIconProps>
  items: {label: string; name: T}[]
  value: T
  onChange: (value: T) => void
}): React.ReactNode
