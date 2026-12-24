import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export type ListWithMembership =
  app.bsky.graph.getListsWithMembership.ListWithMembership
export function createListsWithMembershipQueryKey(args: {
  actor: string
}): readonly ['lists-with-membership', {actor: string}, Record<string, unknown>]
export function useListsWithMembershipQuery(props: {
  actor: string | undefined
  enabled?: boolean
}): UseInfiniteQueryResult<
  InfiniteData<app.bsky.graph.getListsWithMembership.$OutputBody>
>
export function updateListMembershipOptimistically(props: {
  queryClient: QueryClient
  actor: string
  listUri: string
  membershipUri: string
  subject: app.bsky.actor.defs.ProfileView
}): void
export function removeListMembershipOptimistically(props: {
  queryClient: QueryClient
  actor: string
  listUri: string
}): void
