import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseInfiniteQueryResult,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import {type ConvoCacheSnapshot} from './utils/convoCache'
type Snapshot = ConvoCacheSnapshot & {
  prevMemberList: chat.bsky.actor.defs.ProfileViewBasic[] | undefined
}
export function useRemoveFromGroupChat(
  convoId: string | undefined,
  options: {
    onSuccess?: (data: chat.bsky.group.removeMembers.$OutputBody) => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  chat.bsky.group.removeMembers.$OutputBody,
  Error,
  {members: string[]},
  Snapshot | undefined
>
