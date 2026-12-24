import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export const RQKEY_ROOT: 'actor-search'
export function RQKEY(
  query: string,
  limit?: number,
): [typeof RQKEY_ROOT, string, number | undefined]
export function useActorSearch(props: {
  query: string
  enabled?: boolean
  maintainData?: boolean
  limit?: number
}): UseInfiniteQueryResult<
  InfiniteData<app.bsky.actor.searchActors.$OutputBody>
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): IterableIterator<app.bsky.actor.defs.ProfileView, void>
