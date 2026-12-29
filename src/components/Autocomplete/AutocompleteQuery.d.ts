import {type AutocompleteApi, type AutocompleteItemType} from './types'
export function useAutocomplete(input: {
  type: AutocompleteItemType
  query: string
  limit?: number
  showSearchFallback?: boolean
}): AutocompleteApi
