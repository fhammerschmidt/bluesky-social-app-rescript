import {type Sift, type UseSiftReturn} from '@bsky.app/sift'

import {type AutocompleteItem} from './Autocomplete/types'
export * from './Autocomplete/AutocompleteItemEmoji'
export * from './Autocomplete/AutocompleteItemProfile'
export * from './Autocomplete/AutocompleteQuery'
export * from './Autocomplete/AutocompleteUtil'
export * from './Autocomplete/types'
export function Autocomplete(props: {
  inverted?: boolean
  sift: UseSiftReturn
  data: AutocompleteItem[]
  render?: Parameters<typeof Sift<AutocompleteItem>>[0]['render']
  onSelect: (item: AutocompleteItem) => void
  onDismiss: () => void
  fullWidth?: boolean
}): React.ReactElement
export const make: typeof Autocomplete
