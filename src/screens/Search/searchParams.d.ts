/**
 * Structured advanced-search filters that live as sibling URL query params
 * alongside `q` (e.g. /search?q=test&domain=bsky.app). `q` itself holds only
 * free text; these params hold everything configured in the advanced search
 * dialog. All values are strings so they map cleanly to route params; `tag` is
 * space-joined here and split into the lexicon's string[] at the API boundary.
 */
export type SearchFilters = {
  author?: string
  mentions?: string
  domain?: string
  url?: string
  tag?: string
  /**
   * Exclude variants of the list fields above. v2-only; v1 has no structured
   * exclude operators so these are dropped on the legacy path.
   */
  excludeAuthor?: string
  excludeMentions?: string
  excludeDomain?: string
  excludeUrl?: string
  excludeTag?: string
  lang?: string
  since?: string
  until?: string
  /** 'none' | 'only' */
  replies?: string
  /** 'true' */
  media?: string
  /** 'true' */
  video?: string
  /** 'true' */
  following?: string
  /** 'me' */
  from?: string
}

export const FILTER_PARAM_KEYS: readonly [
  'author',
  'mentions',
  'domain',
  'url',
  'tag',
  'excludeAuthor',
  'excludeMentions',
  'excludeDomain',
  'excludeUrl',
  'excludeTag',
  'lang',
  'since',
  'until',
  'replies',
  'media',
  'video',
  'following',
  'from',
]

export function readSearchFilters(
  routeParams: Record<string, unknown> | undefined,
): SearchFilters
export function hasActiveFilters(filters: SearchFilters): boolean
export function countActiveFilters(filters: SearchFilters): number
export type SearchHistoryEntry = {q: string; filters: SearchFilters}
export function serializeHistoryEntry(q: string, filters: SearchFilters): string
export function parseHistoryEntry(stored: string): SearchHistoryEntry
export function hasPostOnlyFilters(filters: SearchFilters): boolean
export function filtersToRouteParams(
  filters: SearchFilters,
): Record<string, string | undefined>
export function definedFilterParams(
  filters: SearchFilters,
): Record<string, string>
export function withoutFilterParams(
  routeParams: Record<string, unknown> | undefined,
): Record<string, unknown>
export function filtersToApiParams(filters: SearchFilters): {
  authors?: string[]
  mentions?: string[]
  domains?: string[]
  urls?: string[]
  hashtags?: string[]
  excludeAuthors?: string[]
  excludeMentions?: string[]
  excludeDomains?: string[]
  excludeUrls?: string[]
  excludeHashtags?: string[]
  language?: string
  since?: string
  until?: string
  hasMedia?: boolean
  hasVideo?: boolean
  following?: boolean
  excludeReplies?: boolean
  repliesOnly?: boolean
}
