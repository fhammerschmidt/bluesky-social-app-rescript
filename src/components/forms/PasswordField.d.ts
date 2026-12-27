import type {ComponentType} from 'react'

import type {InputProps} from './TextField'
export const PasswordField: ComponentType<
  Omit<InputProps, 'secureTextEntry' | 'children'>
>
export const make: typeof PasswordField
