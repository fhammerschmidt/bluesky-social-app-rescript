import type {ComponentType} from 'react'

import type {com} from '#/lexicons'
export const ForgotPasswordForm: ComponentType<{
  error: string
  serviceUrl: string
  serviceDescription: com.atproto.server.describeServer.$OutputBody | undefined
  setError: (v: string) => void
  setServiceUrl: (v: string) => void
  onPressBack: () => void
  onEmailSent: () => void
}>
export const make: typeof ForgotPasswordForm
