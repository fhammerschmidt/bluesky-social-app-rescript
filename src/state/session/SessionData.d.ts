import type {SessionData} from '@atproto/lex-password-session'

import type {SessionAccount} from './types'
export function isSignupQueued(accessJwt: string | undefined): boolean
export function sessionDataToSessionAccount(
  session: SessionData | null | undefined,
  service: string,
  storedPdsUrl?: string,
): SessionAccount | undefined
export function sessionAccountToSessionData(
  account: SessionAccount,
): SessionData
export function isSessionExpired(account: SessionAccount): boolean
