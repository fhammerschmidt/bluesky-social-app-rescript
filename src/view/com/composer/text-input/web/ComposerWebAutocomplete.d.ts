import {type Ref} from 'react'
import {type SuggestionOptions} from '@tiptap/suggestion'

import {type ActorAutocompleteFn} from '#/state/queries/actor-autocomplete'
export interface AutocompleteRef {
  maybeClose: () => boolean
}
export function createSuggestion(props: {
  autocomplete: ActorAutocompleteFn
  autocompleteRef: Ref<AutocompleteRef>
}): Omit<SuggestionOptions, 'editor'>
