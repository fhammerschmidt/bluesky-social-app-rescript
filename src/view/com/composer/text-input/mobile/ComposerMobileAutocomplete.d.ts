import {type ReactNode} from 'react'
export function Autocomplete(props: {
  prefix: string
  onSelect: (item: string) => void
}): ReactNode
