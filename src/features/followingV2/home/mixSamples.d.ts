import {type FeedSource} from '#/features/followingV2/home/api/types'
import {type FeedPostSlice} from '#/features/followingV2/home/queries/postFeed'
type Page = {fetchedAt: number; source?: FeedSource; slices: FeedPostSlice[]}
export function pagesInSampleOrder<P extends Page>(pages: P[]): P[]
export function mixSamples<P extends Page>(
  pages: P[],
  batches: FeedPostSlice[][],
): P[]
