import {type SearchFilters} from '#/screens/Search/searchParams'

export type RepliesFilter = 'all' | 'none' | 'only'
export type MediaFilter = 'all' | 'media' | 'video'
export type FromFilter = 'anyone' | 'following' | 'me'
export type FilterField = 'authors' | 'mentions' | 'domains' | 'urls' | 'tags'
export const FILTER_FIELDS: FilterField[]
export const HANDLE_FIELDS: Set<FilterField>
export type FilterMode = 'include' | 'exclude'
export type AdvancedFilter = {
  id: string
  field: FilterField
  mode: FilterMode
  value: string
}
export function makeFilter(
  field: FilterField,
  value?: string,
  mode?: FilterMode,
): AdvancedFilter
export type DialogState = {
  query: string
  exactPhrase: string
  negatedWords: string
  language: string
  replies: RepliesFilter
  media: MediaFilter
  following: FromFilter
  since: string
  until: string
  filters: AdvancedFilter[]
}
export function parseAdvancedSearch(
  q: string,
  filters: SearchFilters,
): DialogState
export function serializeAdvancedSearch(state: {
  query: string
  exactPhrase: string
  negatedWords: string
  language: string
  replies: RepliesFilter
  media: MediaFilter
  following: FromFilter
  dateSince: string
  dateSinceActive: boolean
  dateUntil: string
  dateUntilActive: boolean
  filters: AdvancedFilter[]
}): {q: string; filters: SearchFilters}
