import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export function RQKEY(uri: string): string[]
export function usePostQuery(
  uri: string | undefined,
): UseQueryResult<app.bsky.feed.defs.PostView, Error>
export function precachePost(
  queryClient: QueryClient,
  uri: string,
  post: app.bsky.feed.defs.PostView,
): void
export function useGetPost(): (options: {
  uri: string
}) => Promise<app.bsky.feed.defs.PostView>
export function useGetPosts(): (options: {
  uris: string[]
}) => Promise<app.bsky.feed.defs.PostView[]>
