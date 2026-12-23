import type {ReactElement} from 'react'

import type {AutocompleteItem} from '#/components/Autocomplete'
import type * as bsky from '#/types/bsky'
export function AutocompleteResults(props: {
  items: AutocompleteItem[]
  isFetching: boolean
  searchText: string
  onSubmit: () => void
  onResultPress: () => void
  onProfileClick: (profile: bsky.profile.AnyProfileView) => void
}): ReactElement
