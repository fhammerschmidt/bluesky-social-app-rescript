import {type Ref} from 'react'
import {type TextInput} from 'react-native'

export declare function GifPickerHeader(props: {
  inputRef: Ref<React.ComponentRef<typeof TextInput>>
  value: string
  onChangeText: (text: string) => void
  onClear: () => void
  onEscape: () => void
}): React.JSX.Element
