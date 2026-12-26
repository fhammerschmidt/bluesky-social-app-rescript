import {type InfiniteData} from '@tanstack/react-query'

import {type LoadedGroupedNotificationsPage} from '../grouped'
import {type NotificationModerationArgs} from './moderate'

export type SelectArgs = NotificationModerationArgs & {
  seenAtMs: number | undefined
}

export function selectNotifications(
  data: InfiniteData<LoadedGroupedNotificationsPage, string | undefined>,
  args: SelectArgs,
): InfiniteData<LoadedGroupedNotificationsPage, string | undefined>
