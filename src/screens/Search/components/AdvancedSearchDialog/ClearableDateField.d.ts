import {type ReactElement} from 'react'
export const DEFAULT_DATE: string
export function ClearableDateField(props: {
  label: string
  value: string
  active: boolean
  accessibilityHint?: string
  maximumDate?: string
  minimumDate?: string
  onConfirm: (value: string) => void
  onClear: () => void
}): ReactElement
