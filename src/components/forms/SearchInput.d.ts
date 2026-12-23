import type {TextInput} from 'react-native'
import type {ComponentRef, ReactElement, Ref} from 'react'

import type * as TextField from '#/components/forms/TextField'

type Props = Omit<TextField.InputProps, 'label'> & {
  label?: TextField.InputProps['label']
  onClearText?: () => void
  hotkey?: boolean
  ref?: Ref<ComponentRef<typeof TextInput>>
}
export function SearchInput(props: Props): ReactElement
