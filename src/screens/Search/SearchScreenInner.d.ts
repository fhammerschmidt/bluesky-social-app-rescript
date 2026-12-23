import type {Dispatch, ReactElement, SetStateAction} from 'react'

import type {SearchParams as RouteSearchParams} from '#/lib/routes/types'
import type {SearchFilters} from './searchParams'
export function SearchScreenInner(props: {
  activeTab: number
  setActiveTab: Dispatch<SetStateAction<number>>
  query: string
  filters: SearchFilters
  hasFilters: boolean
  fromMe: boolean
  headerHeight: number
  focusSearchInput: (tab?: RouteSearchParams['tab']) => void
}): ReactElement
