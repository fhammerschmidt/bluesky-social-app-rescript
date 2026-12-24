import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export const RQKEY_ROOT: 'actor-starter-packs'
export const RQKEY_WITH_MEMBERSHIP_ROOT: 'actor-starter-packs-with-membership'
export function RQKEY(did?: string): [typeof RQKEY_ROOT, string | undefined]
export function RQKEY_WITH_MEMBERSHIP(
  did?: string,
): [typeof RQKEY_WITH_MEMBERSHIP_ROOT, string | undefined]
export function useActorStarterPacksQuery(props: {
  did?: string
  enabled?: boolean
}): UseInfiniteQueryResult<
  InfiniteData<app.bsky.graph.getActorStarterPacks.$OutputBody>
>
export function useActorStarterPacksWithMembershipsQuery(props: {
  did?: string
  enabled?: boolean
}): UseInfiniteQueryResult<
  InfiniteData<app.bsky.graph.getStarterPacksWithMembership.$OutputBody>
>
export function invalidateActorStarterPacksQuery(props: {
  queryClient: QueryClient
  did: string
}): Promise<void>
export function invalidateActorStarterPacksWithMembershipQuery(props: {
  queryClient: QueryClient
  did: string
}): Promise<void>
