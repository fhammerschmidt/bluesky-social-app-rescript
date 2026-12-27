import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoCacheSnapshot} from './utils/convoCache'
type Variables = {name: string}
export function useEditGroupChatName(
  convoId: string | undefined,
  options: {
    onSuccess?: (data: chat.bsky.group.editGroup.$OutputBody) => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  chat.bsky.group.editGroup.$OutputBody,
  Error,
  Variables,
  ConvoCacheSnapshot | undefined
>
