import {type app} from '#/lexicons'
import {type GroupedNotificationsPage} from './types'

/**
 * Resolves every DID and at-uri in a grouped notification response against
 * its related views, dropping groups that can't be rendered.
 */
export function hydratePage(
  res: app.bsky.notification.getGroupedNotifications.$OutputBody,
  options: {viewerDid?: string},
): GroupedNotificationsPage

export {getNewestAt} from './GroupedNotificationDates'
