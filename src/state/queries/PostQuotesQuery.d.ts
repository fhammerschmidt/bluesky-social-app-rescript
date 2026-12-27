import {
  type InfiniteData,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export type QuotesSort = 'latest' | 'top'
export function usePostQuotesQuery(
  resolvedUri: string | undefined,
  options: {quoteSort: QuotesSort; enabled?: boolean},
): UseInfiniteQueryResult<
  InfiniteData<app.bsky.feed.getQuotes.$OutputBody>,
  Error
>
export function fetchNextNonEmptyPage(
  fetchNextPage: () => Promise<{
    data?: {pages: {posts: unknown[]}[]}
    hasNextPage: boolean
    isError: boolean
  }>,
): Promise<void>
