import {type ReactNode} from 'react'

import {
  type GroupedNotificationsFeed,
  type NotificationView,
} from '#/state/queries/notifications/grouped/types'
import type * as bsky from '#/types/bsky'

export type FollowerNotificationView = Extract<
  NotificationView,
  {type: 'follow' | 'followBack'}
>
export function isFollowerNotification(
  notification: NotificationView,
): notification is FollowerNotificationView
export function getFollowers(
  notification: FollowerNotificationView,
): bsky.profile.AnyProfileView[]
export function FollowedYouHeader(): ReactNode
export function FollowerNotification(props: {
  notification: FollowerNotificationView
  profile: bsky.profile.AnyProfileView
}): ReactNode
export function NotificationItem(props: {
  notification: NotificationView
  hasDivider?: boolean
}): ReactNode
export function LoadingSkeleton(props: {
  feed: GroupedNotificationsFeed
}): ReactNode
