import {type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export const DEFAULT_LIMIT: number
export function createGetSuggestedFeedsQueryKey(): string[]
export function useGetSuggestedFeedsQuery(props: {
  enabled?: boolean
}): UseQueryResult<{
  feeds: {feed: app.bsky.feed.defs.GeneratorView; position: number}[]
  recId: string | undefined
}>
