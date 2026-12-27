import {type SessionAccount} from './types'
export const MAX_EXPIRY_RESCUE_GENERATIONS: number
export function pickExpiryRescueCandidate(options: {
  dyingRefreshJwt: string
  candidates: (SessionAccount | undefined)[]
  failedRefreshJwts: ReadonlySet<string>
}): SessionAccount | undefined
