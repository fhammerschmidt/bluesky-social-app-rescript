import {type app} from '#/lexicons'
import {type GroupedNotificationsFeed} from './types'

export function isInGroupedFeed(
  feed: GroupedNotificationsFeed,
  notification: app.bsky.notification.listNotifications.Notification,
): boolean
