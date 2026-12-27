import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export function RQKEY(resolvedUri: string): string[]
export function useLikedByQuery(
  resolvedUri: string | undefined,
): UseInfiniteQueryResult<
  InfiniteData<app.bsky.feed.getLikes.$OutputBody>,
  Error
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
