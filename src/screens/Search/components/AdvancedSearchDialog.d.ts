import type {ReactElement} from 'react'

import type {SearchFilters} from '../searchParams'
export function AdvancedSearchDialog(props: {
  disabled: boolean
  q: string
  filters: SearchFilters
  onSubmit: (q: string, filters: SearchFilters) => void
}): ReactElement
