import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export type QueryProps = {
  category?: string | null
  limit?: number
  enabled?: boolean
}
export const getSuggestedUsersForSeeMoreQueryKeyRoot: 'unspecced-suggested-users-for-explore'
export function createGetSuggestedUsersForSeeMoreQueryKey(
  props: QueryProps,
): (string | number | null | undefined)[]
export function useGetSuggestedUsersForSeeMoreQuery(
  props?: QueryProps,
): UseQueryResult<
  app.bsky.unspecced.getSuggestedUsersForSeeMore.$OutputBody & {
    recId: string | undefined
  }
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
