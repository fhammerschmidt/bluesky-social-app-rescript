import type {SessionData} from '@atproto/lex-password-session'

import type {Schema} from '../persisted/PersistedStore'
import type {Action, State} from './SessionReducer'
import type {AtpSessionEvent, SessionAccount} from './types'

type Reducer = (state: State, action: Action) => State

/**
 * An account reduced to the fields that are safe to ship off-device.
 *
 * Credentials become presence booleans and PII (email, service, pdsUrl) is
 * dropped entirely. The log only ever needs to answer "which account was live,
 * and did it still hold credentials?". The stubs at the bottom of this file are
 * expected to be revived against Sentry, so no payload type may be capable of
 * carrying a live JWT in the first place.
 */
export type RedactedAccount = {
  did: string
  handle: string
  active: boolean | undefined
  status: string | undefined
  signupQueued: boolean | undefined
  hasAccessJwt: boolean
  hasRefreshJwt: boolean
}

/** The account list plus the current did, in redacted form. */
export type RedactedSessionSnapshot = {
  accounts: RedactedAccount[]
  currentDid: string | undefined
}

/** Live session data reduced to identity plus credential presence. */
export type RedactedSessionData = {
  did: string
  handle: string
  hasAccessJwt: boolean
  hasRefreshJwt: boolean
}

/** An action reduced to its discriminant plus the did it targets, if any. */
type RedactedAction = {
  type: Action['type']
  accountDid?: string
}

type Log =
  | {
      type: 'reducer:init'
      state: RedactedSessionSnapshot
    }
  | {
      type: 'reducer:call'
      action: RedactedAction
      prevState: RedactedSessionSnapshot
      nextState: RedactedSessionSnapshot
    }
  | {
      type: 'method:start'
      method:
        'createAccount' | 'login' | 'logout' | 'resumeSession' | 'removeAccount'
      account?: RedactedAccount
    }
  | {
      type: 'method:end'
      method:
        'createAccount' | 'login' | 'logout' | 'resumeSession' | 'removeAccount'
      account?: RedactedAccount
    }
  | {
      type: 'persisted:broadcast'
      data: RedactedSessionSnapshot
    }
  | {
      type: 'persisted:receive'
      data: RedactedSessionSnapshot
    }
  | {
      type: 'bundle:switch'
      prevBundleId: string
      nextBundleId: string
    }
  | {
      /*
       * Dev-only bundle-swap log. Bundles are identified by their opaque ids;
       * the session snapshots record only identity and credential presence.
       */
      type: 'bundle:patch'
      bundleId: string
      prevSession: RedactedSessionData | undefined
      nextSession: RedactedSessionData | undefined
    }

export function redactAccount(
  account: SessionAccount | undefined,
): RedactedAccount | undefined
export function redactState(state: State): RedactedSessionSnapshot
export function redactPersistedSession(
  data: Schema['session'],
): RedactedSessionSnapshot
export function redactSessionData(
  data: SessionData | undefined,
): RedactedSessionData | undefined
export function getBundleId(bundle: object): string
export function wrapSessionReducerForLogging(reducer: Reducer): Reducer
export function addSessionErrorLog(did: string, event: AtpSessionEvent): void
export function addSessionDebugLog(log: Log): void
