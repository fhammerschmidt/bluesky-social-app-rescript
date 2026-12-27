import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseInfiniteQueryResult,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type StructuredQueryKey} from '#/state/queries/util'
import {type chat} from '#/lexicons'
export const JOIN_REQUESTS_THRESHOLD: 20
export function createListJoinRequestsQueryKey(args: {
  convoId: string
}): StructuredQueryKey<{convoId: string}>
export function useListJoinRequestsQuery(args: {
  convoId: string | undefined
  enabled?: boolean
}): UseInfiniteQueryResult<
  InfiniteData<chat.bsky.group.listJoinRequests.$OutputBody>,
  Error
>
