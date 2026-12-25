import {
  type FeedPage,
  type FeedPostSlice,
  type FeedPostSliceItem,
} from '#/state/queries/post-feed'
import {type FeedRow as FollowingV2Row} from '#/features/followingV2/home/PostFeed'
import {type FeedPage as FollowingV2Page} from '#/features/followingV2/home/queries/postFeed'
import {type FeedRow} from './PostFeed'

type Feedback = {
  item: FeedPostSliceItem
  feedContext: string | undefined
  reqId: string | undefined
}

export function getItemsForFeedback(row: FeedRow | FollowingV2Row): Feedback[]
export function isThreadParentAt<T>(arr: T[], index: number): boolean
export function isThreadChildAt<T>(arr: T[], index: number): boolean
export function appendSliceRows(
  output: (FeedRow | FollowingV2Row)[],
  slice: FeedPostSlice,
  index: number,
  lastFetchedAt: number | undefined,
  blockedAuthors: string[],
  pressedUris: Set<string>,
): void
export function appendVideoRows(
  output: (FeedRow | FollowingV2Row)[],
  pages: (FeedPage | FollowingV2Page)[],
  columns: number,
  sourceFeedUri: string,
  blockedAuthors: string[],
): void
