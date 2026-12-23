import {type SearchFilters} from '#/screens/Search/searchParams'
import {type app} from '#/lexicons'

export type ExtractedSearchParams = {
  q: string
  author?: string
  mentions?: string
  domain?: string
  url?: string
  lang?: string
  since?: string
  until?: string
  tag?: string[]
}
export function tokenizeQuery(raw: string): string[]
export function extractFromMe(query: string): {q: string; fromMe: boolean}
export function appendFromMe(query: string, fromMe: boolean): string
export function extractSearchPostsParams(query: string): ExtractedSearchParams

type SearchPostsV2FilterParams = {
  [
    K in Exclude<
      keyof app.bsky.feed.searchPostsV2.$Params,
      'query' | 'limit' | 'cursor' | 'sort'
    >
  ]?: app.bsky.feed.searchPostsV2.$Params[K] extends
    readonly (infer _E)[] | undefined
    ? string[]
    : app.bsky.feed.searchPostsV2.$Params[K] extends string | undefined
      ? string
      : app.bsky.feed.searchPostsV2.$Params[K]
}
export function buildSearchPostsV2Filters(
  embedded: Omit<ExtractedSearchParams, 'q'>,
  filters?: SearchFilters,
): SearchPostsV2FilterParams
