import {
  type InfiniteData,
  type QueryClient,
  type QueryKey,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type chat} from '#/lexicons'
export function RQKEY(
  includeGroupChats: boolean,
): readonly ['convo-unread-counts', boolean]
export const RQKEY_PARTIAL: readonly ['convo-unread-counts']
export const UNREAD_ACCEPTED_CAP: 100
export const UNREAD_REQUEST_CAP: 100
export function useUnreadCountsQuery(): UseQueryResult<
  chat.bsky.convo.getUnreadCounts.$OutputBody,
  Error
>
