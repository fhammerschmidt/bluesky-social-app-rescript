import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoRequestListQueryData} from './listConversationRequests'
import {type ConvoListQueryData} from './listConversations'
type Snapshot = {
  prevConvoListQueries: Array<[QueryKey, ConvoListQueryData | undefined]>
  prevRequestsQueries: Array<[QueryKey, ConvoRequestListQueryData | undefined]>
}
export function useAcceptConversation(
  convoId: string,
  options: {
    onMutate?: () => void
    onSuccess?: (data: chat.bsky.convo.acceptConvo.$OutputBody) => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  chat.bsky.convo.acceptConvo.$OutputBody,
  Error,
  void,
  Snapshot | undefined
>
