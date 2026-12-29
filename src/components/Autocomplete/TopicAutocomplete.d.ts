import {type AutocompleteItem, type AutocompleteTopic} from './types'
export function useTopicAutocomplete(query: string): AutocompleteTopic[]
export function useSearchAutocomplete(query: string): AutocompleteItem[]
