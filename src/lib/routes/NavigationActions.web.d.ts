import {
  type NavigationAction,
  type NavigationProp as BaseNavigationProp,
  type NavigationState,
  type ParamListBase,
} from '@react-navigation/native'
import {type NativeStackNavigationProp} from '@react-navigation/native-stack'

import {type SidebarTab} from '#/lib/routes/tabToNavItem'
import {
  type CommonNavigationDestination,
  type FlatNavigatorParams,
} from '#/lib/routes/types'
import {
  type MessagesParams,
  type NavigationMode,
  type NavigatorState,
} from './NavigationActionTypes'

export type RootNavigatorParams = FlatNavigatorParams
export type RootNavigationProp = BaseNavigationProp<RootNavigatorParams>

/** Web screens share one flat stack; the route generic scopes param updates. */
export type NavigationProp<
  ParamList extends ParamListBase = FlatNavigatorParams,
  RouteName extends keyof ParamList & keyof FlatNavigatorParams =
    keyof ParamList & keyof FlatNavigatorParams,
> = NativeStackNavigationProp<FlatNavigatorParams, RouteName>

export function getTabNavigationAction(
  tab: SidebarTab,
  profileName?: string,
): NavigationAction
export function getTabResetAction(
  tab: SidebarTab,
  profileName?: string,
): NavigationAction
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
