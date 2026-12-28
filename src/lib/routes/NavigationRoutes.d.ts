import type {NavigationProp} from '@react-navigation/native'

import type {RouteParams, State} from './types'
export function getRootNavigation<T extends {}>(
  nav: NavigationProp<T>,
): NavigationProp<T>
export function getCurrentRoute(
  state?: State,
): State['routes'][number] | {name: string; params: undefined}
export function isStateAtTabRoot(state: State | undefined): boolean
export function isTab(current: string, route: string): boolean
export function isCurrentProfileRoute(props: {
  routeName: string
  profileName?: string
  currentHandle?: string
}): boolean
export enum TabState {
  InsideAtRoot,
  Inside,
  Outside,
}
export function getTabState(state: State | undefined, tab: string): TabState
type ExistingState = {name: string; params?: RouteParams}
export function buildStateObject(
  stack: string,
  route: string,
  params: RouteParams,
  state?: ExistingState[],
):
  | {
      index: number
      routes: {name: string; params: RouteParams; state?: undefined}[]
    }
  | {
      index: number
      routes: {
        name: string
        state: {index: number; routes: ExistingState[]}
        params?: undefined
      }[]
    }
