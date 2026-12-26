import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export declare const bookmarksQueryKeyRoot: string
export declare function createBookmarksQueryKey(): string[]
export declare function useBookmarksQuery(): UseInfiniteQueryResult<
  InfiniteData<app.bsky.bookmark.getBookmarks.$OutputBody>,
  Error
>
export declare function truncateAndInvalidate(qc: QueryClient): Promise<void>
export declare function optimisticallySaveBookmark(
  qc: QueryClient,
  post: app.bsky.feed.defs.PostView,
): Promise<void>
export declare function optimisticallyDeleteBookmark(
  qc: QueryClient,
  args: {uri: string},
): Promise<void>
export declare function findAllPostsInQueryData(
  qc: QueryClient,
  uri: string,
): Generator<app.bsky.feed.defs.PostView, undefined>
