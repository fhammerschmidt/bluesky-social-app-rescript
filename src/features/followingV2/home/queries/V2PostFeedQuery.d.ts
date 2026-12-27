import {type ModerationOpts} from '@bsky/sdk/moderation'
import {
  type InfiniteData,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type FeedViewPostsSlice} from '#/lib/api/FeedSlice'
import {type FeedAPI} from '#/features/followingV2/home/api/types'
import {type app} from '#/lexicons'
import {
  type FeedDescriptor,
  type FeedPage,
  type FeedParams,
  type FeedPostSlice,
} from './postFeed'
export function RQKEY(
  feedDesc: FeedDescriptor,
  params?: FeedParams,
): [string, string, FeedParams]
export function usePostFeedQuery(
  feedDesc: FeedDescriptor,
  params?: FeedParams,
  opts?: {enabled?: boolean; ignoreFilterFor?: string},
): UseInfiniteQueryResult<InfiniteData<FeedPage> | undefined, Error> & {
  isPageFillLimited: boolean
}
export function toFeedPostSlice(
  slice: FeedViewPostsSlice,
  options: {
    moderationOpts: ModerationOpts
    ignoreFilterFor?: string
    isDiscover?: boolean
  },
): FeedPostSlice | undefined
export function pollLatest(
  page: FeedPage | undefined,
  api: FeedAPI,
): Promise<boolean | undefined>
export function hasUnseenPosts(
  page: FeedPage | undefined,
  feed: app.bsky.feed.defs.FeedViewPost[],
): boolean
