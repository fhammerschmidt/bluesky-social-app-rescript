import {type ReactElement} from 'react'

import {type MediaFilter} from './advancedSearchUtils'
export function MediaDropdown(props: {
  value: MediaFilter
  onChange: (value: MediaFilter) => void
}): ReactElement
