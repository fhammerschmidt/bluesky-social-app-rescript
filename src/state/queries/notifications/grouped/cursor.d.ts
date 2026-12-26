import {type GroupedNotificationsPage} from './types'

export function getNextCursor(
  pages: Pick<GroupedNotificationsPage, 'cursor' | 'notifications'>[],
): string | undefined
