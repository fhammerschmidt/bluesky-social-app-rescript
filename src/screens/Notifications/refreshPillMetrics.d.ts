import {
  type GroupedNotificationsFeed,
  type LoadedGroupedNotificationsPage,
} from '#/state/queries/notifications/grouped'
import {type AnalyticsContextType, type Metrics} from '#/analytics'
export type RefreshPillHideReason =
  Metrics['notifications:refreshPill:hide']['reason']
export const IMPRESSION_DELAY_MS: number
export function refreshPillHideReason(props: {
  isInView: boolean
  isFetchingTop: boolean
  topRequestedAt: number | undefined
  shownTopRequestedAt: number
}): RefreshPillHideReason
export function useRefreshPillMetrics(props: {
  metric: AnalyticsContextType['metric']
  tab: GroupedNotificationsFeed
  isInView: boolean
  visible: boolean
  top: Pick<LoadedGroupedNotificationsPage, 'requestedAt'> | undefined
  isFetchingTop: boolean
  onPress: () => void
}): () => void
