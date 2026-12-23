import type {ReactElement} from 'react'

import type {AdvancedFilter} from './advancedSearchUtils'
export function FilterBlock(props: {
  filter: AdvancedFilter
  onChange: (patch: Partial<AdvancedFilter>) => void
  onRemove: () => void
  onSubmitEditing?: () => void
}): ReactElement
