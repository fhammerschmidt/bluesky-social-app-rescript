import {type AutocompleteItemProps, type AutocompleteTopic} from './types'
export function AutocompleteItemTopic(
  props: AutocompleteItemProps,
): React.ReactElement | null
export function TopicSuggestion(props: {
  topic: AutocompleteTopic
  children: (label: string, content: React.ReactElement) => React.ReactNode
}): React.ReactNode
export const make: typeof AutocompleteItemTopic
