import {type RefObject} from 'react'

import {type GroupedNotificationsFeed} from '#/state/queries/notifications/grouped'
import {type Metrics} from '#/analytics'
export type RefreshReason = Metrics['notifications:refresh']['reason']
export function useReturnToScreen(input: {
  activeFeed: RefObject<GroupedNotificationsFeed>
  checkLatest: (
    feed: GroupedNotificationsFeed,
    reason: RefreshReason,
    options?: {isScrolledDown?: boolean},
  ) => void
  peekLatest: (feed: GroupedNotificationsFeed) => void
  scrolledDownFeeds: RefObject<Set<GroupedNotificationsFeed>>
}): void
