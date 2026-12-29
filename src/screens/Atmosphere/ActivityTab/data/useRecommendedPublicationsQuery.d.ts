import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type AtmosphereContent} from '#/components/atmosphere/atmosphereContent'
import type * as bsky from '#/types/bsky'
import {type RecommendedItem} from './mix'
export type RecommendedPublication = RecommendedItem & {
  content: Extract<AtmosphereContent, {type: 'publication'}>
}
type SelectedData = {
  items: RecommendedPublication[]
  recIdStr: string
  feedUri: string
  feedDid: string
}
export function useRecommendedPublicationsQuery(): UseQueryResult<SelectedData>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<bsky.profile.AnyProfileView, void>
