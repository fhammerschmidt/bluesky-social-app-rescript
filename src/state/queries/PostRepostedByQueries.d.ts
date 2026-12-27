import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export function RQKEY(resolvedUri: string): string[]
export function usePostRepostedByQuery(
  resolvedUri: string | undefined,
): UseInfiniteQueryResult<
  InfiniteData<app.bsky.feed.getRepostedBy.$OutputBody>,
  Error
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
