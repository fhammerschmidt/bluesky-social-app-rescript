import {
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export function createPostgateQueryKey(postUri: string): string[]
export function usePostgateQuery(input: {
  postUri: string
}): UseQueryResult<app.bsky.feed.postgate.Main | null, Error>
export function useWritePostgateMutation(): UseMutationResult<
  void,
  Error,
  {postUri: string; postgate: app.bsky.feed.postgate.Main}
>
export function useToggleQuotepostEnabledMutation(): UseMutationResult<
  void,
  Error,
  {postUri: string; action: 'enable' | 'disable'}
>
