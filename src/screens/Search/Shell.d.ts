import {type SearchFilters} from './searchParams'
export function SearchScreenShell({
  queryParam,
  testID,
  fixedParams,
  navButton,
  inputPlaceholder,
  isExplore,
}: {
  queryParam: string
  testID: string
  fixedParams?: SearchFilters
  navButton?: 'back' | 'menu'
  inputPlaceholder?: string
  isExplore?: boolean
}): import('react').ReactElement
