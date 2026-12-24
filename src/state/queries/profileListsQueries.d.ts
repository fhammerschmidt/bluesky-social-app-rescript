import {
  type InfiniteData,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export const RQKEY_ROOT: 'profile-lists'
export function RQKEY(did: string): string[]
export function useProfileListsQuery(
  did: string,
  opts?: {enabled?: boolean},
): UseInfiniteQueryResult<InfiniteData<app.bsky.graph.getLists.$OutputBody>>
