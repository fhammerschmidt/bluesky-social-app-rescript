import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export function RQKEY(did: string, sort?: 'latest' | 'top'): string[]
export function useProfileFollowersQuery(
  did?: string,
  options?: {sort?: 'latest' | 'top'},
): UseInfiniteQueryResult<
  InfiniteData<app.bsky.graph.getFollowers.$OutputBody>,
  Error
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
