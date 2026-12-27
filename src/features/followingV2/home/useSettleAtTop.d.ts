import {type FeedDescriptor, type FeedParams} from './queries/postFeed'
export const SETTLE_AT_TOP_LIMIT: number
export const SETTLE_QUIET_MS: number
export type SettleAtTopHandlers = {
  onBeginDrag: () => void
  onEndDrag: (offsetY: number, velocityY: number) => void
  onMomentumEnd: (offsetY: number) => void
  onLeaveTop: () => void
}
export function useSettleAtTop(
  feedDesc: FeedDescriptor,
  params: FeedParams | undefined,
  props: {enabled: boolean; onRestAtTop?: () => void},
): SettleAtTopHandlers
