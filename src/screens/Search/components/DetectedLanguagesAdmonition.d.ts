import {type SearchFilters} from '../searchParams'
export function DetectedLanguagesAdmonition(props: {
  query: string
  filters: SearchFilters
  sort?: 'top' | 'latest'
  enabled: boolean
  onPressLanguage: (code: string) => void
}): import('react').ReactElement | null
