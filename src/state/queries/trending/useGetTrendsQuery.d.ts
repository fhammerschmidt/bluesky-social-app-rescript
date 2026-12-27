import {type hasMutedWord} from '@bsky/sdk/moderation'
import {type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export const DEFAULT_LIMIT: number
export const DEFAULT_FETCH_LIMIT: number
type QueryProps = {
  fetchLimit?: number
  limit?: number
  refetchOnWindowFocus?: boolean
}
export function filterTrends(
  trends: app.bsky.unspecced.getTrends.$OutputBody['trends'],
  mutedWords: Parameters<typeof hasMutedWord>[0]['mutedWords'],
  limit: number,
): app.bsky.unspecced.defs.TrendView[]
export function createGetTrendsQueryKey(
  fetchLimit?: number,
): (string | {limit: number})[]
export function useGetTrendsQuery(props?: QueryProps): UseQueryResult<{
  recId: string | undefined
  trends: app.bsky.unspecced.defs.TrendView[]
}>
