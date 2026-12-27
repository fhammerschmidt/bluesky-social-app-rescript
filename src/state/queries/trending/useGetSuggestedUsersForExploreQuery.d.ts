import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export type QueryProps = {category?: string | null; limit?: number}
export const getSuggestedUsersForExploreQueryKeyRoot: 'unspecced-suggested-users-for-explore'
export function createGetSuggestedUsersForExploreQueryKey(
  props: QueryProps,
): (string | number | null | undefined)[]
export function useGetSuggestedUsersForExploreQuery(
  props?: QueryProps,
): UseQueryResult<
  app.bsky.unspecced.getSuggestedUsersForExplore.$OutputBody & {
    recId: string | undefined
  }
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
