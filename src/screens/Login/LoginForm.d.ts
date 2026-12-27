import {type ComponentType} from 'react'

import {type com} from '#/lexicons'

export type LoginFormProps = {
  error: string
  serviceUrl: string
  serviceDescription: com.atproto.server.describeServer.$OutputBody | undefined
  initialHandle: string
  setError: (value: string) => void
  setServiceUrl: (value: string) => void
  onPressRetryConnect: () => void
  onPressBack: () => void
  onPressForgotPassword: () => void
  onAttemptSuccess: () => void
  onAttemptFailed: () => void
  onPressCreateAccount: () => void
}
export const LoginForm: ComponentType<LoginFormProps>
export const make: ComponentType<LoginFormProps>
