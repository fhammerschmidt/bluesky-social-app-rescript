import {type OnSessionChange, type SessionBundle} from './SessionCore'
import {type SessionAccount} from './types'
export function createSessionBundleAndCreateAccount(
  input: {
    service: string
    email: string
    password: string
    handle: string
    birthDate: Date
    inviteCode?: string
    verificationPhone?: string
    verificationCode?: string
  },
  onSessionChange: OnSessionChange,
): Promise<{account: SessionAccount; bundle: SessionBundle}>
