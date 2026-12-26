import {type QueryClient} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
import {type GroupedNotificationsPage} from './grouped/types'

export {
  createGroupActorsQueryKey,
  createGroupedNotificationsQueryKey,
  getGroupedNotificationsTop,
  peekGroupedNotifications,
  refreshGroupedNotifications,
} from './grouped/GroupedNotificationQueries'
export type {
  ActorGroup,
  GroupedNotificationsFeed,
  GroupedNotificationsPage,
  NotificationView,
  NotificationViewType,
  ParentPost,
} from '#/state/queries/notifications/grouped/types'

/**
 * A page as the query caches it.
 */
export type LoadedGroupedNotificationsPage = GroupedNotificationsPage & {
  /**
   * When the page was requested, in ms since the epoch.
   */
  requestedAt: number
}

/**
 * How far a feed has got on the server, from a peek. See
 * `peekGroupedNotifications`.
 */
export type GroupedNotificationsPeek = Pick<
  LoadedGroupedNotificationsPage,
  'requestedAt' | 'newestAt'
>

export {
  useGroupActorsQuery,
  useGroupedNotificationsQuery,
} from './grouped/GroupedNotificationHooks'

export function findAllPostsInQueryData(
  queryClient: QueryClient,
  uri: string,
): Generator<app.bsky.feed.defs.PostView, void>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<bsky.profile.AnyProfileView, void>
