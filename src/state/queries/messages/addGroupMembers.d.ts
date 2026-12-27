import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseInfiniteQueryResult,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
import * as bsky from '#/types/bsky'
import {type ConvoCacheSnapshot} from './utils/convoCache'
type Snapshot = ConvoCacheSnapshot & {
  prevMemberList: chat.bsky.actor.defs.ProfileViewBasic[] | undefined
}
export function useAddGroupMembers(
  convoId: string | undefined,
  options: {
    onSuccess?: (data: chat.bsky.group.addMembers.$OutputBody) => void
    onError?: (error: Error) => void
  },
): UseMutationResult<
  chat.bsky.group.addMembers.$OutputBody,
  Error,
  {members: string[]; profiles: bsky.profile.AnyProfileView[]},
  Snapshot | undefined
>
