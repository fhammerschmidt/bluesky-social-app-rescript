import {type ReactElement} from 'react'

import {type FromFilter} from './advancedSearchUtils'
export function FromDropdown(props: {
  value: FromFilter
  onChange: (value: FromFilter) => void
}): ReactElement
