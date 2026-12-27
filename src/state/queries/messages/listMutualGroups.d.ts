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
export function createListMutualGroupsQueryKey(args: {
  subject: string
}): StructuredQueryKey<{subject: string}>
export function useListMutualGroupsQuery(args: {
  subject: string | undefined
  enabled?: boolean
  limit?: number
}): UseInfiniteQueryResult<
  InfiniteData<chat.bsky.group.listMutualGroups.$OutputBody>,
  Error
>
