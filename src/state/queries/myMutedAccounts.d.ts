import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export function RQKEY(): string[]
export function useMyMutedAccountsQuery(): UseInfiniteQueryResult<
  InfiniteData<app.bsky.graph.getMutes.$OutputBody>,
  Error
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
