import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoListQueryData} from './list-conversations'
import {type ConvoRequestListQueryData} from './listConversationRequests'
type Snapshot = {
  prevConvoListQueries: Array<[QueryKey, ConvoListQueryData | undefined]>
  prevRequestsQueries: Array<[QueryKey, ConvoRequestListQueryData | undefined]>
}
type ReadSnapshot = Snapshot & {
  prevUnreadCountsQueries: Array<
    [QueryKey, chat.bsky.convo.getUnreadCounts.$OutputBody | undefined]
  >
}
export function useUpdateAllRead(
  status: 'accepted' | 'request',
  options: {
    onMutate?: () => void
    onSuccess?: () => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  chat.bsky.convo.updateAllRead.$OutputBody,
  Error,
  void,
  ReadSnapshot | undefined
>
