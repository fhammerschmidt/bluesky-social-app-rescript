import {type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export interface SuggestedStarterPacksData {
  starterPacks: app.bsky.graph.defs.StarterPackView[]
  recIdStr?: string
  recId?: string
}
export type SuggestedStarterPacksOptions = {
  enabled?: boolean
  overrideInterests?: string[]
}
export function createSuggestedStarterPacksQueryKey(
  interests?: string[],
): (string | undefined)[]
export function createOnboardingSuggestedStarterPacksQueryKey(
  interests?: string[],
): (string | undefined)[]
export function useSuggestedStarterPacksQuery(
  options: SuggestedStarterPacksOptions,
): UseQueryResult<SuggestedStarterPacksData>
export function useOnboardingSuggestedStarterPacksQuery(
  options: SuggestedStarterPacksOptions,
): UseQueryResult<SuggestedStarterPacksData>
