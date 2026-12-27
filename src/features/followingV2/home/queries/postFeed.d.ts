import {type ModerationOpts} from '@bsky/sdk/moderation'
import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type FeedViewPostsSlice} from '#/lib/api/FeedSlice'
import {type FeedTuner} from '#/lib/api/FeedTuner'
import {type FeedPostSlice} from '#/state/queries/FeedPostSelection'
import {type FeedDescriptor} from '#/state/queries/PostFeedDescriptor'
import {
  type FeedAPI,
  type FeedSource,
} from '#/features/followingV2/home/api/types'
import {type NewPostsCheckTrigger} from '#/features/followingV2/home/useNewPostsCheck'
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
  feedCacheKey?: 'discover' | 'explore' | undefined
}

/** Everything needed to fetch the page after the one it follows. */
export type RQPageParam = undefined | {cursor: string; source?: FeedSource}

/**
 * The fork's key prefixes the descriptor with `v2|`, so it never shares a
 * cache entry with the legacy feed, and legacy single-feed filters (another
 * screen refreshing or resetting the same feed) don't reach it. It keeps the
 * legacy root and the descriptor's text, so cache-wide operations still reach
 * it: post and profile shadows and the thread cache walk the root, label and
 * language changes reset or invalidate the root, and block changes match the
 * DID in `queryKey[1]`. The walkers read `pages[].feed`, so the fork's pages
 * must keep a `feed` of `FeedViewPost`s.
 */

export interface FeedPageUnselected {
  cursor: string | undefined
  /**
   * The server's cursor for the newest boundary of this page. Following pages
   * have one, once the appview supports it.
   */
  startCursor?: string
  /**
   * The `since` the page was requested with, on a page put above the others
   * (see {@link usePostFeedPrepend}). The server echoes it as the cursor
   * when the range it bounds is exhausted, so the page sits right on the one
   * below. Any other cursor leaves a gap between them (see {@link gapBelow}).
   */
  since?: string
  /** See {@link FeedSource}. */
  source?: FeedSource
  feed: app.bsky.feed.defs.FeedViewPost[]
  fetchedAt: number
}

export interface FeedPage {
  tuner: FeedTuner
  cursor: string | undefined
  /** See {@link FeedPageUnselected}. */
  startCursor?: string
  /** See {@link FeedPageUnselected}. */
  since?: string
  source?: FeedSource
  slices: FeedPostSlice[]
  fetchedAt: number
}

export type PostFeedData = InfiniteData<FeedPageUnselected, RQPageParam>

export type PrependTrigger = 'restore' | NewPostsCheckTrigger

/**
 * The page a view's prepends put above where the reader was, which they
 * haven't reached yet. Until they do, the next prepend fetches from the same
 * place again and replaces it, rather than stacking another page on top.
 */
export type StagedPage = {
  /** The page's `fetchedAt`. */
  fetchedAt: number
  /** Whether the pill offers its posts. */
  offered: boolean
  /**
   * Whether more posts than fit on a page were newer than where it was
   * fetched from, last time that was checked, so nothing more is fetched
   * until the reader reaches it.
   */
  isFull: boolean
}

export type GapFillOutcome = 'filled' | 'failed' | 'superseded'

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

export function usePostFeedFetcher(feedDesc: FeedDescriptor): {
  createFeedApi: () => FeedAPI
  fetchPage: (
    pageParam: RQPageParam,
    options?: {since?: string; limit?: number},
  ) => Promise<FeedPageUnselected>
}

/** A refresh replaces the top only if it still owns the cached range. */
export function usePostFeedRefresh(
  feedDesc: FeedDescriptor,
  params?: FeedParams,
): {
  refresh: () => Promise<FeedPageUnselected | undefined>
  error: Error | undefined
  isRefreshing: boolean
  isPending: () => boolean
}
export const PROCESS_STARTED_AT: number
/** Newer ranges are staged until read; a pending prepend is shared. */
export function usePostFeedPrepend(
  feedDesc: FeedDescriptor,
  params: FeedParams | undefined,
  options: {
    enabled: boolean
    topFetchedAt: number | undefined
    listAtRest: () => Promise<void>
    isRefreshing: () => boolean
  },
): {
  run: (
    trigger: PrependTrigger,
  ) => Promise<FeedPageUnselected | undefined> | undefined
  check: (
    trigger: NewPostsCheckTrigger,
  ) => Promise<FeedPageUnselected | undefined> | undefined
  isOwed: () => boolean
  staged: StagedPage | undefined
  markRead: () => void
  onBeginDrag: () => void
  onPageSeen: (fetchedAt: number) => void
}
export function gapBelow(
  pages: readonly Pick<
    FeedPageUnselected,
    'cursor' | 'startCursor' | 'since'
  >[],
  index: number,
): 'open' | 'filled' | undefined
export function findGaps(
  pages: readonly Pick<
    FeedPage,
    'cursor' | 'startCursor' | 'since' | 'slices'
  >[],
): Map<number, 'open' | 'filled'>
export function usePostFeedGapFill(
  feedDesc: FeedDescriptor,
  params?: FeedParams,
): (cursor: string) => Promise<GapFillOutcome>
export function usePostFeedSettle(
  feedDesc: FeedDescriptor,
  params?: FeedParams,
): (before: PostFeedData | undefined) => Promise<boolean>
