import {type ComponentType} from 'react'
import {type NativeStackScreenProps} from '@react-navigation/native-stack'

import {type CommonNavigatorParams} from '#/lib/routes/types'

export const StarterPackScreen: ComponentType<
  NativeStackScreenProps<CommonNavigatorParams, 'StarterPack'>
>
export const StarterPackScreenShort: ComponentType<
  NativeStackScreenProps<CommonNavigatorParams, 'StarterPackShort'>
>
export const StarterPackScreenInner: ComponentType<{
  routeParams: CommonNavigatorParams['StarterPack']
}>
