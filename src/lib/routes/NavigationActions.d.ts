import {type BottomTabNavigationProp} from '@react-navigation/bottom-tabs'
import {
  type CompositeNavigationProp,
  type NavigationAction,
  type NavigationProp as BaseNavigationProp,
  type NavigationState,
  type ParamListBase,
} from '@react-navigation/native'
import {type NativeStackNavigationProp} from '@react-navigation/native-stack'

import {type SidebarTab} from '#/lib/routes/tabToNavItem'
import {
  type BottomTabNavigatorParams,
  type CommonNavigationDestination,
  type CommonNavigatorParams,
} from '#/lib/routes/types'
import {
  type MessagesParams,
  type NavigationMode,
  type NavigatorState,
} from './NavigationActionTypes'

export type RootNavigatorParams = BottomTabNavigatorParams
export type RootNavigationProp = BaseNavigationProp<RootNavigatorParams>

/** Native screen navigation, scoped to the known child stack and current route. */
export type NavigationProp<
  ParamList extends ParamListBase = CommonNavigatorParams,
  RouteName extends keyof ParamList & string = keyof ParamList & string,
> = CompositeNavigationProp<
  NativeStackNavigationProp<ParamList, RouteName>,
  BottomTabNavigationProp<RootNavigatorParams>
>

export function getTabNavigationAction(
  tab: SidebarTab,
  profileName?: string,
): NavigationAction
export function getTabResetAction(tab: SidebarTab): NavigationAction
export function getHomeNavigationAction(
  state?: NavigatorState,
  mode?: NavigationMode,
): NavigationAction
export function getMessagesNavigationAction(
  params?: MessagesParams,
  state?: NavigatorState,
  mode?: NavigationMode,
): NavigationAction
export function getCommonNavigationAction(
  destination: CommonNavigationDestination,
  state?: NavigationState,
): NavigationAction
