import {
  type InfiniteData,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export const RQKEY_ROOT: 'starter-pack-search'
export function RQKEY(
  query: string,
  limit?: number,
): (string | number | undefined)[]
export function useStarterPackSearch(options: {
  query: string
  enabled?: boolean
  maintainData?: boolean
  limit?: number
}): UseInfiniteQueryResult<
  InfiniteData<app.bsky.graph.searchStarterPacksV2.$OutputBody>,
  Error
>
