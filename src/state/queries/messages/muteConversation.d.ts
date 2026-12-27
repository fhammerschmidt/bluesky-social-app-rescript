import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoCacheSnapshot} from './utils/convoCache'
type Variables = {mute: boolean}
export function useMuteConvo(
  convoId: string | undefined,
  options: {
    onSuccess?: (data: chat.bsky.convo.muteConvo.$OutputBody) => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  chat.bsky.convo.muteConvo.$OutputBody,
  Error,
  Variables,
  ConvoCacheSnapshot | undefined
>
