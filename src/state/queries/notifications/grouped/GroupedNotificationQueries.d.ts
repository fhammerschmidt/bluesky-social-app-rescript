import {type Client} from '@atproto/lex'
import {type QueryClient} from '@tanstack/react-query'

import {type StructuredQueryKey} from '#/state/queries/util'
import {
  type GroupedNotificationsPeek,
  type LoadedGroupedNotificationsPage,
} from '../grouped'
import {type GroupedNotificationsFeed} from './types'

export const groupedNotificationsQueryKeyRoot: 'grouped-notifications'
export const groupActorsQueryKeyRoot: 'group-actors'
export const pageSize: 30
export function createGroupedNotificationsQueryKey(args: {
  feed: GroupedNotificationsFeed
}): StructuredQueryKey<{feed: GroupedNotificationsFeed}>
export function createGroupActorsQueryKey(args: {
  notificationId: string
}): StructuredQueryKey<{notificationId: string}>
export function refreshGroupedNotifications(
  queryClient: QueryClient,
  feed: GroupedNotificationsFeed,
): Promise<void>
export function getGroupedNotificationsTop(
  queryClient: QueryClient,
  feed: GroupedNotificationsFeed,
): LoadedGroupedNotificationsPage | undefined
export function peekGroupedNotifications(
  client: Client,
  feed: GroupedNotificationsFeed,
): Promise<GroupedNotificationsPeek>
export function loadGroupedNotificationsPage(
  client: Client,
  feed: GroupedNotificationsFeed,
  viewerDid: string | undefined,
  input: {pageParam: string | undefined},
): Promise<LoadedGroupedNotificationsPage>
