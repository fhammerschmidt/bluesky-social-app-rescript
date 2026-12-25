import {type ReactElement} from 'react'

import {
  type HomeTabNavigatorParams,
  type NativeStackScreenProps,
} from '#/lib/routes/types'
import {type SavedFeedSourceInfo} from '#/state/queries/feedQueries'
import {type UsePreferencesQueryResponse} from '#/state/queries/preferences/types'

export function HomeScreenReady(
  props: NativeStackScreenProps<HomeTabNavigatorParams, 'Home' | 'Start'> & {
    preferences: UsePreferencesQueryResponse
    pinnedFeedInfos: SavedFeedSourceInfo[]
  },
): ReactElement
