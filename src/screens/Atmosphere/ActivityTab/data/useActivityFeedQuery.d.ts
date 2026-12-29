import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type AtmosphereContent} from '#/components/atmosphere/atmosphereContent'
import type * as bsky from '#/types/bsky'
import {type ActivityFeedRow, type RecommendedItem} from './mix'
export const useActivityFeedQueryRoot: 'useActivityFeedQuery'
export type Livestream = Extract<AtmosphereContent, {type: 'livestream'}>
type SelectedData = InfiniteData<ActivityFeedRow[], string | undefined> & {
  recommendations:
    | {
        items: RecommendedItem[]
        recIdStr: string
        feedUri: string
        feedDid: string
      }
    | undefined
  livestreams: Livestream[]
}
export function useActivityFeedQuery(): UseInfiniteQueryResult<SelectedData>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<bsky.profile.AnyProfileView, void>
