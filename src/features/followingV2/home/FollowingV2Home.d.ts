import {type ReactElement} from 'react'

import {
  type HomeTabNavigatorParams,
  type NativeStackScreenProps,
} from '#/lib/routes/types'

export function HomeScreen(
  props: NativeStackScreenProps<HomeTabNavigatorParams, 'Home' | 'Start'>,
): ReactElement
