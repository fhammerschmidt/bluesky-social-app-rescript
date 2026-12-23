import {type FilterField} from './advancedSearchUtils'
export function useFilterFieldLabels(): Record<
  FilterField,
  {title: string; label: string}
>
