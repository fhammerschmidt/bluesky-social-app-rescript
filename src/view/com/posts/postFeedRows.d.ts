import {
  type FeedPage,
  type FeedPostSlice,
  type FeedPostSliceItem,
} from '#/state/queries/LegacyPostFeedQuery'
import {type FeedRow as FollowingV2Row} from '#/features/followingV2/home/FollowingV2PostFeed'
import {type FeedPage as FollowingV2Page} from '#/features/followingV2/home/queries/postFeed'
import {type FeedRow} from './LegacyPostFeed'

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
  sourceFeedUri: string | undefined,
  blockedAuthors: string[],
): void

export type PlanInput = {
  description: import('@bsky/sdk/richtext').RichText | undefined | null
  isFetched: boolean
  isError: boolean
  isEmpty: boolean
  lastFetchedAt: number | undefined
  data: {pages: (FeedPage | FollowingV2Page)[]} | undefined | null
  feed: string
  feedType: string
  feedUriOrActorDid: string | undefined
  feedTab: string | undefined
  hasSession: boolean
  showProgressInterstitial: boolean | undefined
  trendingVideoDisabled: boolean
  videoGridColumns: number
  isVideoFeed: boolean
  areVideoFeedsEnabled: boolean
  hasPressedShowLessUris: Set<string>
  ageAssuranceBannerState: {visible: boolean}
  isCurrentFeedAtStartupSelected: boolean
  blockedOrMutedAuthors: string[]
  trendingIndices: {topics: number; accounts: number; videos: number}
}

export function planLegacy(input: PlanInput): FeedRow[]

export function getPostPosition(
  rows: (FeedRow | FollowingV2Row)[],
  key: string,
): number | undefined
