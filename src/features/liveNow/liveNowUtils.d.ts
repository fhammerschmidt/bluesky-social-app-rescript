import {type I18n} from '@lingui/core'

import {type app} from '#/lexicons'

export function getValidLiveStatusRecord(
  statusRecord: unknown,
): app.bsky.actor.status.Main | null
export function getLiveLinkFromStatusRecord(statusRecord: unknown): string
export function displayDuration(i18n: I18n, durationInMinutes: number): string
export function getLiveServiceNames(domains: Set<string>): {
  names: string[]
  formatted: string
}
export function getLiveNowHost(url: string): string
export function isAllowedLiveNowHost(
  host: string,
  allowedHosts: Set<string>,
): boolean
export function isStatusStillActive(timeStr: string | undefined): boolean
