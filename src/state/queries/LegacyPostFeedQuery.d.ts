import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type FeedAPI} from '#/lib/api/feed/types'
import {
  type FeedPostNumbering,
  type ValidFeedPostNumbering,
} from '#/lib/api/FeedSlice'
import {type FeedTuner} from '#/lib/api/FeedTuner'
import {type FeedPostSlice} from '#/state/queries/FeedPostSelection'
import {type FeedDescriptor} from '#/state/queries/PostFeedDescriptor'
import {type app} from '#/lexicons'
export {
  type FeedPostSlice,
  type FeedPostSliceItem,
} from '#/state/queries/FeedPostSelection'
export {
  type AuthorFilter,
  type FeedDescriptor,
} from '#/state/queries/PostFeedDescriptor'

export interface FeedParams {
  mergeFeedEnabled?: boolean
  mergeFeedSources?: string[]
  feedCacheKey?: 'discover' | 'explore' | undefined
}

export const RQKEY_ROOT: 'post-feed'
export function RQKEY(
  feedDesc: FeedDescriptor,
  params?: FeedParams,
): [string, FeedDescriptor, FeedParams]

export interface FeedPageUnselected {
  api: FeedAPI
  cursor: string | undefined
  feed: app.bsky.feed.defs.FeedViewPost[]
  fetchedAt: number
}

export interface FeedPage {
  api: FeedAPI
  tuner: FeedTuner
  cursor: string | undefined
  slices: FeedPostSlice[]
  fetchedAt: number
}

export function usePostFeedQuery(
  feedDesc: FeedDescriptor,
  params?: FeedParams,
  opts?: {enabled?: boolean; ignoreFilterFor?: string},
): UseInfiniteQueryResult<InfiniteData<FeedPage>, Error> & {
  isPageFillLimited: boolean
}
export function pollLatest(
  page: FeedPage | undefined,
): Promise<boolean | undefined>
export function resetPostsFeedQueries(
  queryClient: QueryClient,
  timeout?: number,
): void
export function resetProfilePostsQueries(
  queryClient: QueryClient,
  did: string,
  timeout?: number,
): void
export function isFeedPostSlice(v: unknown): v is FeedPostSlice
export function findAllPostsInQueryData(
  queryClient: QueryClient,
  uri: string,
): Generator<app.bsky.feed.defs.PostView, undefined>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileViewBasic, undefined>
export function findPostNumberingInQueryData(
  queryClient: QueryClient,
  uri: string,
): ValidFeedPostNumbering | undefined
