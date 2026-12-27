import {type TemporaryPushClient} from '#/lib/notifications/notifications'
import {type SessionAccount} from './types'
export {isSessionExpired, isSignupQueued} from './SessionData'
export function readLastActiveAccount(): SessionAccount | undefined
export function createTemporaryClientsAndResume(
  accounts: SessionAccount[],
): Promise<TemporaryPushClient[]>
