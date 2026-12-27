import type {TextInputProps} from 'react-native'
import type {ComponentType} from 'react'
export function normalizeCode(value: string): string
export function isValidCode(value?: string): boolean
export const TokenField: ComponentType<
  {isInvalid?: boolean} & Pick<
    TextInputProps,
    | 'testID'
    | 'autoFocus'
    | 'autoComplete'
    | 'returnKeyType'
    | 'blurOnSubmit'
    | 'accessibilityHint'
    | 'editable'
    | 'value'
    | 'onChangeText'
    | 'onFocus'
    | 'onSubmitEditing'
  >
>
export const make: typeof TokenField
