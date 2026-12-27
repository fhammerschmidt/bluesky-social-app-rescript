import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
type Options = {did: string; enabled?: boolean; staleTime?: number}
type Data = {
  suggestions: app.bsky.actor.defs.ProfileView[]
  recId: string | undefined
}
export function suggestedFollowsByActorQueryKey(did: string): string[]
export function useSuggestedFollowsByActorQuery(
  options: Options,
): UseQueryResult<Data>
export function useSuggestedFollowsByActorWithDismiss(options: Options): {
  profiles: {actor: bsky.profile.AnyProfileView; recId: string | undefined}[]
  recId: string | undefined
  onDismiss: (did: string) => void
  isLoading: boolean
  error: Error | null
}
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
