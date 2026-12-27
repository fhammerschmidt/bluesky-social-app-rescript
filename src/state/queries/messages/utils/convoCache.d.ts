import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'

type ConvoUpdater = (
  prev: chat.bsky.convo.defs.ConvoView,
) => chat.bsky.convo.defs.ConvoView | undefined
export type ConvoCacheSnapshot = {
  prevConvo: chat.bsky.convo.defs.ConvoView | undefined
  prevListEntries: Array<
    [QueryKey, InfiniteData<chat.bsky.convo.listConvos.$OutputBody> | undefined]
  >
}
export function updateConvoOptimistic(
  queryClient: QueryClient,
  convoId: string,
  updater: ConvoUpdater,
): ConvoCacheSnapshot
export function rollbackConvoOptimistic(
  queryClient: QueryClient,
  convoId: string,
  snapshot: ConvoCacheSnapshot,
): void
