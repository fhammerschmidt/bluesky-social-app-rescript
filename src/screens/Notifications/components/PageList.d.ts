import {type ReactNode} from 'react'
import {type SharedValue} from 'react-native-reanimated'

import {
  type GroupedNotificationsFeed,
  type GroupedNotificationsPeek,
  type LoadedGroupedNotificationsPage,
} from '#/state/queries/notifications/grouped'
export function PageList(props: {
  feed: GroupedNotificationsFeed
  pageIndex: number
  /**
   * The height of the screen's header, which the list starts beneath.
   */
  headerOffset: number
  /**
   * The height of the part of the header that hides on scroll.
   */
  titleHeight: SharedValue<number>
  /**
   * Snapshot of when notifications were last seen, shared by every tab so
   * they all tint the same, until any of them refreshes.
   */
  seenAt?: Date
  /**
   * Called with the feed's first page whenever it changes, so the screen can
   * take its `seenAt` snapshot from the feed's first load.
   */
  onFirstLoad: (
    feed: GroupedNotificationsFeed,
    page: LoadedGroupedNotificationsPage,
  ) => void
  /**
   * Refetches the feed's first page, then updates the screen's `seenAt`
   * snapshot from it, and brings other tabs along. Resolves once the feed's
   * own refetch settles.
   */
  refresh: (feed: GroupedNotificationsFeed) => Promise<void>
  /**
   * The screen's last peek at the feed, which offers the "Refresh" pill if
   * it found anything newer than the feed has loaded.
   */
  peek?: GroupedNotificationsPeek
  /**
   * Called when loading what's new after the tab button or a pill was
   * pressed starts, and again when it settles, successfully or not.
   */
  onLoadingLatestChange?: (isLoading: boolean) => void
  onScrolledDownChange?: (isScrolledDown: boolean) => void
  /**
   * Called with whether this feed has loaded completely and has nothing in
   * it, e.g. so the screen can drop its tabs when there are no
   * notifications at all.
   */
  onEmptyChange?: (isEmpty: boolean) => void
}): ReactNode
