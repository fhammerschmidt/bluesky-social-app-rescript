import {type ComponentType} from 'react'
export const SetNewPasswordForm: ComponentType<{
  error: string
  serviceUrl: string
  setError: (v: string) => void
  onPressBack: () => void
  onPasswordSet: () => void
}>
export const make: typeof SetNewPasswordForm
