import {type UsePreferencesQueryResponse} from '#/state/queries/preferences'
import {type SessionAccount} from '#/state/session'
import {type AnalyticsContextType} from '#/analytics'
import {type Geolocation} from '#/geolocation/geolocationProvider'
import {type app} from '#/lexicons'

export type EnabledCheckProps = {
  features: AnalyticsContextType['features']
  currentAccount: SessionAccount
  currentProfile: app.bsky.actor.defs.ProfileViewDetailed
  preferences: UsePreferencesQueryResponse
  geolocation: Geolocation
}

export function createIsEnabledCheck(
  cb: (props: EnabledCheckProps) => boolean,
): (props: EnabledCheckProps) => boolean
export function isDaysOld(days: number, createdAt?: string): boolean
export function isExistingUserAsOf(date: string, createdAt?: string): boolean
