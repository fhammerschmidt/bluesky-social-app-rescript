import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export type QueryProps = {limit?: number}
export const getSuggestedUsersForDiscoverQueryKeyRoot: 'unspecced-suggested-users-for-explore'
export function createGetSuggestedUsersForDiscoverQueryKey(
  props: QueryProps,
): (string | number | undefined)[]
export function useGetSuggestedUsersForDiscoverQuery(
  props?: QueryProps,
): UseQueryResult<
  app.bsky.unspecced.getSuggestedUsersForDiscover.$OutputBody & {
    recId: string | undefined
  }
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
