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
export const RQKEY_ROOT: 'listConvoMembers'
export function listConvoMembersQueryKey(
  convoId: string,
): StructuredQueryKey<{convoId: string}>
export function useListConvoMembersQuery(args: {
  convoId: string
  placeholderData?: chat.bsky.actor.defs.ProfileViewBasic[]
}): UseQueryResult<chat.bsky.actor.defs.ProfileViewBasic[], Error>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<chat.bsky.actor.defs.ProfileViewBasic, void>
