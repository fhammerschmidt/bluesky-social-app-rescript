import {type Client} from '@atproto/lex'
import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export function RQKEY(uri: string): string[]
export function RQKEY_ALL(uri: string): string[]
export function useListMembersQuery(
  uri?: string,
  limit?: number,
): UseInfiniteQueryResult<InfiniteData<app.bsky.graph.getList.$OutputBody>>
export function useAllListMembersQuery(
  uri?: string,
): UseQueryResult<app.bsky.graph.defs.ListItemView[]>
export function getAllListMembers(
  client: Client,
  uri: string,
): Promise<app.bsky.graph.defs.ListItemView[]>
export function invalidateListMembersQuery(props: {
  queryClient: QueryClient
  uri: string
}): Promise<void>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): IterableIterator<app.bsky.actor.defs.ProfileView, void>
