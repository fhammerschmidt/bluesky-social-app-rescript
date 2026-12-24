import {
  type InfiniteData,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export const RQKEY_ROOT: 'profile-feedgens'
export function RQKEY(did: string): string[]
export function useProfileFeedgensQuery(
  did: string,
  opts?: {enabled?: boolean},
): UseInfiniteQueryResult<InfiniteData<app.bsky.feed.getActorFeeds.$OutputBody>>
