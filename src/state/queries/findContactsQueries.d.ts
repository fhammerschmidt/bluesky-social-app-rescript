import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type Match} from '#/components/contacts/contactsFlowState'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
export const findContactsStatusQueryKey: string[]
export const findContactsGetMatchesQueryKey: string[]
export function useContactsSyncStatusQuery(): UseQueryResult<app.bsky.contact.getSyncStatus.$OutputBody>
export function useContactsMatchesQuery(): UseInfiniteQueryResult<
  InfiniteData<app.bsky.contact.getMatches.$OutputBody>
>
export function optimisticRemoveMatch(
  queryClient: QueryClient,
  did: string,
): void
export function findContactsMatchesPassthroughQueryKey(
  dids: string[],
): (string | string[])[]
export function useMatchesPassthroughQuery(matches: Match[]): Match[]
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): IterableIterator<bsky.profile.AnyProfileView>
