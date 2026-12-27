import type * as AgeRange from 'expo-age-range'

import {
  type AgeAssuranceFlags,
  type AgeAssuranceMetadata,
  type AgeAssuranceState,
} from '#/ageAssurance/ageAssuranceTypes'
import {type OtherRequiredDataStatus} from '#/ageAssurance/data'
import {type Geolocation} from '#/geolocation/geolocationProvider'
import {type app} from '#/lexicons'

export function computeAgeAssuranceState(input: {
  hasSession: boolean
  geolocation: Geolocation
  config?: app.bsky.ageassurance.defs.Config
  state?: app.bsky.ageassurance.defs.State
  metadata?: AgeAssuranceMetadata
  otherRequiredDataStatus: OtherRequiredDataStatus
  deviceSignals?: AgeRange.AgeRangeResponse
}): AgeAssuranceState

export function unsafeGetAndComputeAgeAssurance(input: {did: string}): {
  state: AgeAssuranceState
  flags?: AgeAssuranceFlags
}
export function useAgeAssuranceState(): AgeAssuranceState
export function useOnAgeAssuranceAccessUpdate(
  cb: (state: AgeAssuranceState) => void,
): void
