import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoListQueryData} from './list-conversations'
export const RQKEY_ROOT: 'convo'
export function RQKEY(convoId: string): string[]
export function useConvoQuery(args: {
  convoId: string
}): UseQueryResult<chat.bsky.convo.defs.ConvoView, Error>
export function precacheConvoQuery(
  queryClient: QueryClient,
  convo: chat.bsky.convo.defs.ConvoView,
): void
type ReadSnapshot = {
  prevListQueries: Array<[QueryKey, ConvoListQueryData | undefined]>
  prevUnreadCountsQueries: Array<
    [QueryKey, chat.bsky.convo.getUnreadCounts.$OutputBody | undefined]
  >
}
export function useMarkAsReadMutation(): UseMutationResult<
  void,
  Error,
  {convoId?: string; messageId?: string},
  ReadSnapshot | undefined
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<chat.bsky.actor.defs.ProfileViewBasic, void>
