import {type ReactElement} from 'react'

import {type RepliesFilter} from './advancedSearchUtils'
export function RepliesDropdown(props: {
  value: RepliesFilter
  onChange: (value: RepliesFilter) => void
}): ReactElement
