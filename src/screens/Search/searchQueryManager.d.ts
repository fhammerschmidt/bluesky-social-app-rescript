import {type SearchParams as RouteSearchParams} from '#/lib/routes/types'
import {type SearchFilters} from './searchParams'
export function getTabIndex(tab?: RouteSearchParams['tab']): number
export function scrollToTopWeb(): void
export function withoutSearchParams(
  routeParams: Record<string, unknown> | undefined,
): Record<string, unknown>
export function useQueryManager(props: {
  initialQuery: string
  fixedParams?: SearchFilters
}): {
  query: string
  fromMe: boolean
  filters: SearchFilters
  setFilters: (next: SearchFilters) => void
  hasFilters: boolean
}
