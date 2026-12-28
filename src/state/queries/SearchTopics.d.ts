import {type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export function useSearchTopicsQuery(
  q: string,
  enabled: boolean,
  options?: {limit?: number; staleTime?: number; keepPreviousResults?: boolean},
): UseQueryResult<app.bsky.feed.searchTopics.TopicView[], Error>
