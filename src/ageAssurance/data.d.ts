import {type ReactElement, type ReactNode} from 'react'
import type * as AgeRange from 'expo-age-range'
import {type Client} from '@atproto/lex'
import {type UseQueryResult} from '@tanstack/react-query'

import {
  type AgeAssuranceDeviceSignals,
  type AgeAssuranceMetadata,
} from '#/ageAssurance/ageAssuranceTypes'
import {type app, type chat} from '#/lexicons'

type DidInput = {did: string}
type ClientInput = {appviewClient: Client}
type AccountInput = {accountClient: Client}
type ServerData = app.bsky.ageassurance.getState.$OutputBody
export function setCreatedAtForDid(input: DidInput & {createdAt: string}): void
export function setBirthdateForDid(input: DidInput & {birthdate: string}): void
export const configQueryKey: string[]
export function getConfig(): Promise<app.bsky.ageassurance.getConfig.$OutputBody>
export function getConfigFromCache():
  app.bsky.ageassurance.getConfig.$OutputBody | undefined
export function prefetchConfig(): void
export function refetchConfig(): Promise<app.bsky.ageassurance.getConfig.$OutputBody>
export function useConfigQuery(): UseQueryResult<app.bsky.ageassurance.getConfig.$OutputBody>
export function createServerStateQueryKey(input: DidInput): string[]
export function getServerState(input: ClientInput): Promise<ServerData | null>
export function getServerStateFromCache(input: DidInput): ServerData | undefined
export function prefetchServerState(input: ClientInput): Promise<void>
export function refetchServerState(
  input: ClientInput,
): Promise<ServerData | null | undefined>
export function usePatchServerState(): (
  next: app.bsky.ageassurance.defs.State,
) => void
export function useServerStateQuery(): UseQueryResult<ServerData | null>
export type OtherRequiredData = {
  birthdate: string | undefined
  actorDeclaration?: chat.bsky.actor.declaration.Main
}
export type OtherRequiredDataStatus = 'pending' | 'error' | 'success'
export function createOtherRequiredDataQueryKey(input: DidInput): string[]
export function getOtherRequiredDataFromCache(
  input: DidInput,
): OtherRequiredData | undefined
export function setOtherRequiredDataActorDeclarationCache(
  input: DidInput & {actorDeclaration: chat.bsky.actor.declaration.Main},
): void
export function prefetchOtherRequiredData(input: AccountInput): Promise<void>
export function usePatchOtherRequiredData(): (next: OtherRequiredData) => void
export function useOtherRequiredDataQuery(): UseQueryResult<OtherRequiredData>
export function createDeviceSignalsQueryKey(input: DidInput): string[]
export function getDeviceSignals(): Promise<
  AgeRange.AgeRangeResponse | undefined
>
export function getDeviceSignalsMapFromCache(
  input: DidInput,
): AgeAssuranceDeviceSignals | undefined
export function getDeviceSignalsFromCacheForRegion(
  input: DidInput & {region: app.bsky.ageassurance.defs.ConfigRegion},
): AgeRange.AgeRangeResponse | undefined
export function setDeviceSignalsForRegion(
  input: DidInput & {
    region: {countryCode: string; regionCode?: string}
    signals: AgeRange.AgeRangeResponse
  },
): void
export function prefetchDeviceSignals(input: ClientInput): Promise<void>
export function useDeviceSignalsQuery(): UseQueryResult<
  AgeRange.AgeRangeResponse | undefined
>
export function prefetchAgeAssuranceServerData(
  input: ClientInput & AccountInput,
): Promise<PromiseSettledResult<void | undefined>[]>
export function clearAgeAssuranceServerDataForDid(input: DidInput): void
export function clearAgeAssuranceServerDataForAll(): void
export type AgeAssuranceServerData = {
  config: app.bsky.ageassurance.defs.Config | undefined
  state: app.bsky.ageassurance.defs.State | undefined
  metadata: AgeAssuranceMetadata | undefined
  otherRequiredDataStatus: OtherRequiredDataStatus
  deviceSignals: AgeRange.AgeRangeResponse | undefined
}
export function useAgeAssuranceServerDataContext(): AgeAssuranceServerData
export function AgeAssuranceServerDataProvider(props: {
  children: ReactNode
}): ReactElement
