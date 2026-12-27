import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

/** @deprecated use unstableCacheProfileView instead */
export function precacheProfile(
  queryClient: QueryClient,
  profile: bsky.profile.AnyProfileView,
): void
export function RQKEY(did: string): string[]
export const profilesQueryKeyRoot: 'profiles'
export function profilesQueryKey(handles: string[]): (string | string[])[]
export function useProfileQuery(options: {
  did: string | undefined
  staleTime?: number
}): UseQueryResult<app.bsky.actor.defs.ProfileViewDetailed>
export function useProfilesQuery(options: {
  handles: string[]
  maintainData?: boolean
}): UseQueryResult<app.bsky.actor.getProfiles.$OutputBody>
export function usePrefetchProfileQuery(): (did: string) => Promise<void>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileViewDetailed, void>
export function findProfileQueryData(
  queryClient: QueryClient,
  did: string,
): app.bsky.actor.defs.ProfileViewDetailed | undefined
