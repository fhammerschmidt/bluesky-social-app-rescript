import {type createBottomTabNavigator} from '@react-navigation/bottom-tabs'

import {
  type BottomTabNavigatorParams,
  type FlatNavigatorParams,
} from '#/lib/routes/types'
import {type createNativeStackNavigatorWithAuth} from '#/view/shell/createNativeStackNavigatorWithAuth'
type Tabs = ReturnType<
  typeof createBottomTabNavigator<BottomTabNavigatorParams>
>
type Flat = ReturnType<
  typeof createNativeStackNavigatorWithAuth<FlatNavigatorParams>
>
export function TabsNavigator(props: {
  layout: React.ComponentProps<Tabs['Navigator']>['layout']
}): React.JSX.Element
export function FlatNavigator(props: {
  layout: React.ComponentProps<Flat['Navigator']>['layout']
}): React.JSX.Element
