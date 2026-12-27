import type {Client} from '@atproto/lex'
import type {
  PasswordSession,
  PasswordSessionOptions,
  SessionData,
} from '@atproto/lex-password-session'

import type {AtpSessionEvent, SessionAccount} from './types'
export {
  isSignupQueued,
  sessionAccountToSessionData,
  sessionDataToSessionAccount,
} from './SessionData'
export {networkAwareFetch} from './SessionNetwork'
export type {AtpSessionEvent} from './types'
export type SessionBundle = {
  session: PasswordSession
  appviewClient: Client
  pdsClient: Client
  chatClient: Client
  firstPartyProxyClient: Client
  thirdPartyProxyClient: Client
  readonly service: URL
}

export type OnSessionChange = (
  bundle: SessionBundle,
  did: string,
  event: AtpSessionEvent,
  sessionData?: SessionData,
) => void

export type PublicSessionBundle = {
  session: null
  appviewClient: Client
  pdsClient: Client
  chatClient: Client
  firstPartyProxyClient: Client
  thirdPartyProxyClient: Client
  readonly service: URL
}

export function registerBundleKillSwitch(
  bundle: SessionBundle,
  kill: () => void,
): void
export function buildBundle(
  session: PasswordSession,
  storedPdsUrl?: string,
): SessionBundle
export function makeSessionHooks(options: {
  onSessionChange: OnSessionChange
  getBundle: () => SessionBundle
  getDid: () => string
}): PasswordSessionOptions & {arm(): void; kill(): void}
export function createPublicSessionBundle(): PublicSessionBundle
export function finishPreparation<T>(
  bundle: SessionBundle,
  preparation: Promise<unknown>,
  snapshot: () => T,
): Promise<T>
export function createSessionBundleAndResume(
  storedAccount: SessionAccount,
  onSessionChange: OnSessionChange,
): Promise<{account: SessionAccount; bundle: SessionBundle}>
export function createSessionBundleAndLogin(
  input: {
    service: string
    identifier: string
    password: string
    authFactorToken?: string
  },
  onSessionChange: OnSessionChange,
): Promise<{account: SessionAccount; bundle: SessionBundle}>
export function createSessionBundleFromStoredAccount(
  storedAccount: SessionAccount,
  onSessionChange: OnSessionChange,
  shouldActivate?: (bundle: SessionBundle, account: SessionAccount) => boolean,
): {account: SessionAccount; bundle: SessionBundle} | undefined
export function sessionDataToSessionAccountOrThrow(
  session: PasswordSession,
): SessionAccount
export function disposeBundle(bundle: SessionBundle | PublicSessionBundle): void
