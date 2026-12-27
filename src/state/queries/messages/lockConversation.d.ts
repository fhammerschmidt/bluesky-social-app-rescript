import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoCacheSnapshot} from './utils/convoCache'
type Variables = {lock: boolean; silent?: boolean}
export function useLockConvo(
  convoId: string | undefined,
  options: {
    onSuccess?: (
      data: chat.bsky.convo.lockConvo.$OutputBody,
      variables: Variables,
    ) => void
    onError?: (error: Error, variables: Variables) => void
  },
): UseMutationResult<
  chat.bsky.convo.lockConvo.$OutputBody,
  Error,
  Variables,
  ConvoCacheSnapshot | undefined
>
