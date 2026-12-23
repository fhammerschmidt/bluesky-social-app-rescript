import {type AutocompleteItem} from '#/components/Autocomplete'

export type AutocompleteInputProps = {
  label: string
  value: string
  placeholder?: string
  onChangeText: (text: string) => void
  onSubmitEditing?: () => void
}

export function lastTokenOf(value: string): string
export function appendSelection(
  value: string,
  lastToken: string,
  item: AutocompleteItem,
): string | null
