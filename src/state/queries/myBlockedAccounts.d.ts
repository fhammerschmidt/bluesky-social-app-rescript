import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export function RQKEY(): string[]
export function useMyBlockedAccountsQuery(): UseInfiniteQueryResult<
  InfiniteData<app.bsky.graph.getBlocks.$OutputBody>,
  Error
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
