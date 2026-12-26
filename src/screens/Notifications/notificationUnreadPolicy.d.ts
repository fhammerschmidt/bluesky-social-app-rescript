import {
  type GroupedNotificationsFeed,
  type GroupedNotificationsPeek,
  type LoadedGroupedNotificationsPage,
} from '#/state/queries/notifications/grouped'
import {type UnreadCheck} from '#/state/queries/notifications/types'

export type FeedLoad = Pick<
  LoadedGroupedNotificationsPage,
  'requestedAt' | 'newestAt' | 'seenAt'
> & {feed: GroupedNotificationsFeed}

export function nextSeenAt(input: {
  load: FeedLoad
  isRefresh: boolean
  snapshot: Date | undefined
}): Date | undefined

export const MARK_READ_SAFETY_WINDOW_MS: 10000

export function getMarkReadAt(load: FeedLoad): Date | undefined

export function isRefreshPillVisible(input: {
  feed: GroupedNotificationsFeed
  isActive: boolean
  check: UnreadCheck | undefined
  peek?: GroupedNotificationsPeek
  top:
    Pick<LoadedGroupedNotificationsPage, 'requestedAt' | 'newestAt'> | undefined
  isFetchingTop: boolean
}): boolean
