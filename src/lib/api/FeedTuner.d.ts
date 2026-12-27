import {type FeedViewPostsSlice} from '#/lib/api/FeedSlice'
import {type app} from '#/lexicons'

export interface FeedTuner {
  seenKeys: Set<string>
  seenUris: Set<string>
  seenRootUris: Set<string>
  tunerFns: FeedTunerFn[]
}
export type FeedTunerFn = (
  tuner: FeedTuner,
  slices: FeedViewPostsSlice[],
  dryRun: boolean,
) => FeedViewPostsSlice[]
export function make(tunerFns: FeedTunerFn[]): FeedTuner
export function tune(
  tuner: FeedTuner,
  feed: app.bsky.feed.defs.FeedViewPost[],
  dryRun: boolean,
): FeedViewPostsSlice[]
export const removeReposts: FeedTunerFn
