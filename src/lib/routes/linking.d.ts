import type {getActionFromState} from '@react-navigation/native'

import type {buildStateObject} from './NavigationRoutes'
import type {State} from './types'
export const LINKING: {
  prefixes: string[]
  getPathFromState(state: State): string
  getStateFromPath(
    path: string,
  ): ReturnType<typeof buildStateObject> | undefined
  getActionFromState: typeof getActionFromState
}
export function getNavigationActionFromPath(
  path: string,
): ReturnType<typeof getActionFromState>
