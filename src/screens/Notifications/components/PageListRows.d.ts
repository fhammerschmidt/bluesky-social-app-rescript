import {
  type GroupedNotificationsFeed,
  type NotificationView,
} from '#/state/queries/notifications/grouped'
import type * as bsky from '#/types/bsky'
import {type FollowerNotificationView} from './NotificationItem/NotificationItem'
type Row =
  | {type: 'section'; key: string; section: 'today' | 'earlier'}
  | {
      type: 'notification'
      key: string
      notification: NotificationView
      /**
       * Whether a divider separates it from the notification above. Only
       * drawn when `SHOW_ROW_BORDERS` is on.
       */
      hasDivider: boolean
    }
  | {type: 'followersHeader'; key: string}
  | {
      type: 'follower'
      key: string
      notification: FollowerNotificationView
      profile: bsky.profile.AnyProfileView
    }
  | {type: 'loading'; key: string}
  | {type: 'empty'; key: string}
  | {type: 'error'; key: string}
  | {type: 'loadMoreError'; key: string}
export function getPlaceholderRow(props: {
  isError: boolean
  isEmpty: boolean
}): Row
export function buildRows(
  notifications: NotificationView[],
  feed: GroupedNotificationsFeed,
): Row[]
