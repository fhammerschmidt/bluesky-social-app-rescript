import {
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export function labelerInfoQueryKey(did: string): string[]
export function labelersInfoQueryKey(dids: string[]): (string | string[])[]
export function useLabelerInfoQuery(options: {
  did?: string
  enabled?: boolean
}): UseQueryResult<app.bsky.labeler.defs.LabelerViewDetailed>
export function useLabelersInfoQuery(options: {
  dids: string[]
}): UseQueryResult<app.bsky.labeler.defs.LabelerView[]>
export function useLabelersDetailedInfoQuery(options: {
  dids: string[]
}): UseQueryResult<app.bsky.labeler.defs.LabelerViewDetailed[]>
export function useRemoveLabelersMutation(): UseMutationResult<
  void,
  Error,
  {dids: string[]}
>
export function useLabelerSubscriptionMutation(): UseMutationResult<
  void,
  Error,
  {did: string; subscribe: boolean}
>
