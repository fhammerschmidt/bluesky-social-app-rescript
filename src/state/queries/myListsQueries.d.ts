import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export type MyListsFilter =
  'all' | 'curate' | 'mod' | 'all-including-subscribed'
export function RQKEY(filter: MyListsFilter): string[]
export function useMyListsQuery(
  filter: MyListsFilter,
): UseQueryResult<app.bsky.graph.defs.ListView[]>
export function invalidate(qc: QueryClient, filter?: MyListsFilter): void
