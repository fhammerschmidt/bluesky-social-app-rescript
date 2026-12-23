import {type ReactElement} from 'react'
export function ClearableInput(props: {
  label: string
  value: string
  placeholder?: string
  onChangeText: (text: string) => void
  onSubmitEditing?: () => void
}): ReactElement
