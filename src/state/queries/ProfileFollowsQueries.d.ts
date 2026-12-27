import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export function RQKEY(did: string, sort?: 'latest' | 'top'): string[]
export function useProfileFollowsQuery(
  did: string | undefined,
  options?: {limit?: number; sort?: 'latest' | 'top'},
): UseInfiniteQueryResult<
  InfiniteData<app.bsky.graph.getFollows.$OutputBody>,
  Error
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
