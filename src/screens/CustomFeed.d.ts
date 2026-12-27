import {type NativeStackScreenProps} from '@react-navigation/native-stack'

import {type CommonNavigatorParams} from '#/lib/routes/types'
import {type FeedSourceFeedInfo} from '#/state/queries/feedQueries'
import {type FeedParams} from '#/state/queries/LegacyPostFeedQuery'
import {type UsePreferencesQueryResponse} from '#/state/queries/preferences'
export function CustomFeedScreen(
  props: NativeStackScreenProps<CommonNavigatorParams, 'CustomFeed'>,
): React.ReactNode
export function CustomFeedScreenInner(props: {
  preferences: UsePreferencesQueryResponse
  feedInfo: FeedSourceFeedInfo
  feedParams: FeedParams | undefined
}): React.ReactNode
