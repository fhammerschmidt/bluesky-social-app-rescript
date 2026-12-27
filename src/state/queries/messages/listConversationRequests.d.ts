import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseInfiniteQueryResult,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
export const RQKEY_ROOT: 'convo-request-list'
export function RQKEY(limit?: number): (string | number)[]
export type ConvoRequestListQueryData = {
  pageParams: Array<string | undefined>
  pages: Array<chat.bsky.convo.listConvoRequests.$OutputBody>
}
export type ConvoRequestItem =
  chat.bsky.convo.listConvoRequests.$OutputBody['requests'][number]
export function useListConvoRequests(args?: {
  enabled?: boolean
  limit?: number
}): UseInfiniteQueryResult<
  InfiniteData<chat.bsky.convo.listConvoRequests.$OutputBody>,
  Error
>
export function optimisticUpdate(
  chatId: string,
  old: ConvoRequestListQueryData | undefined,
  updateFn: (
    convo: chat.bsky.convo.defs.ConvoView,
  ) => chat.bsky.convo.defs.ConvoView,
): ConvoRequestListQueryData | undefined
export function optimisticDelete(
  chatId: string,
  old: ConvoRequestListQueryData | undefined,
): ConvoRequestListQueryData | undefined
export function markAllRead(
  old: ConvoRequestListQueryData | undefined,
): ConvoRequestListQueryData | undefined
export function optimisticDeleteJoinRequest(
  convoId: string,
  old: ConvoRequestListQueryData | undefined,
): ConvoRequestListQueryData | undefined
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<chat.bsky.actor.defs.ProfileViewBasic, void>
