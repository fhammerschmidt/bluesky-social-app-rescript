import {type ComponentType} from 'react'
import {type NativeStackScreenProps} from '@react-navigation/native-stack'

import {type CommonNavigatorParams} from '#/lib/routes/types'
export const Wizard: ComponentType<
  NativeStackScreenProps<
    CommonNavigatorParams,
    'StarterPackEdit' | 'StarterPackWizard'
  >
>
export const make: typeof Wizard
