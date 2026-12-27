import type * as AgeRange from 'expo-age-range'
import {type ModerationPrefs} from '@bsky/sdk/moderation'

import {
  type AgeAssuranceFlags,
  type AgeAssuranceMetadata,
  type AgeAssuranceState,
} from '#/ageAssurance/ageAssuranceTypes'
import {type Geolocation} from '#/geolocation/geolocationProvider'
import {type app} from '#/lexicons'

export function getAgeAssuranceRegionConfigForGeolocation(
  config: app.bsky.ageassurance.defs.Config,
  geolocation: Geolocation,
): app.bsky.ageassurance.defs.ConfigRegion | undefined
export function getAgeAssuranceRegionConfigWithFallback(
  config: app.bsky.ageassurance.defs.Config,
  geolocation: Geolocation,
): app.bsky.ageassurance.defs.ConfigRegion
export function getRegionAdditionalVerificationMethods(
  region: app.bsky.ageassurance.defs.ConfigRegion,
): NonNullable<
  app.bsky.ageassurance.defs.ConfigRegion['additionalVerificationMethods']
>
export function regionAllowsDeviceVerification(
  region: app.bsky.ageassurance.defs.ConfigRegion,
): boolean
export function createRegionKey(region: {
  countryCode: string
  regionCode?: string
}): string
export function getAgeAssuranceDataFromDeviceSignals(
  region: app.bsky.ageassurance.defs.ConfigRegion,
  deviceSignals: AgeRange.AgeRangeResponse | undefined,
): {assuredAge?: number}
export function canBirthdateUpdateIncreaseAccess(input: {
  region: app.bsky.ageassurance.defs.ConfigRegion
  metadata?: AgeAssuranceMetadata
  deviceSignals?: AgeRange.AgeRangeResponse
}): boolean
export function useAgeAssuranceRegionConfig():
  app.bsky.ageassurance.defs.ConfigRegion | undefined
export function useAgeAssuranceRegionConfigWithFallback(): app.bsky.ageassurance.defs.ConfigRegion
export function isLegacyBirthdateBug(birthDate: string): boolean
export function isUnderAge(birthDate: string, age: number): boolean
export function getBirthdateStringFromAge(age: number): string
export function makeAgeRestrictedModerationPrefs(
  prefs: ModerationPrefs,
): ModerationPrefs
export function computeAgeAssuranceFlags(input: {
  state: AgeAssuranceState
  regionConfig: app.bsky.ageassurance.defs.ConfigRegion
  metadata?: AgeAssuranceMetadata
  deviceSignals?: AgeRange.AgeRangeResponse
}): AgeAssuranceFlags
export function createGeolocationString(
  geolocation: Geolocation,
  appLang: string,
): string | undefined
