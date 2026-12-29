import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type SearchFilters} from '#/screens/Search/searchParams'
import {type app} from '#/lexicons'

type KeyInput = {
  query: string
  sort?: string
  filters?: SearchFilters
  topic?: string
}
type Options = {
  query: string
  sort?: 'top' | 'latest'
  enabled?: boolean
  filters?: SearchFilters
  topic?: string
}
export function searchPostsV2QueryKey(
  input: KeyInput,
): (string | SearchFilters | undefined)[]
export function useSearchPostsV2Query(
  options: Options,
): UseInfiniteQueryResult<
  InfiniteData<app.bsky.feed.searchPostsV2.$OutputBody>,
  Error
>
export function findAllPostsInQueryData(
  client: QueryClient,
  uri: string,
): Generator<app.bsky.feed.defs.PostView, undefined>
