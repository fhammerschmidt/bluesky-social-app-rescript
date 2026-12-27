import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export type QueryProps = {
  category?: string | null
  limit?: number
  enabled?: boolean
  overrideInterests: string[]
}
export const getSuggestedOnboardingUsersQueryKeyRoot: 'unspecced-suggested-onboarding-users'
export function createGetSuggestedOnboardingUsersQueryKey(
  props: QueryProps,
): (string | number | null | undefined)[]
export function useGetSuggestedOnboardingUsersQuery(
  props: QueryProps,
): UseQueryResult<
  app.bsky.unspecced.getSuggestedOnboardingUsers.$OutputBody & {
    recId: string | undefined
  }
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
