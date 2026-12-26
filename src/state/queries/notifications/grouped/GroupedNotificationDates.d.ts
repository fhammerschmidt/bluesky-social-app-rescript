import {type app} from '#/lexicons'

export function getNewestAt(
  groups: app.bsky.notification.getGroupedNotifications.$OutputBody['groups'],
): number | undefined
