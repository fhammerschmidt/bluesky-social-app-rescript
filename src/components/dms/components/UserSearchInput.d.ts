import {type ComponentRef, type ReactNode, type RefObject} from 'react'
import {type TextInput} from 'react-native'

export function UserSearchInput(props: {
  value: string
  onChangeText: (text: string) => void
  onEscape: () => void
  inputRef: RefObject<ComponentRef<typeof TextInput> | null>
}): ReactNode
