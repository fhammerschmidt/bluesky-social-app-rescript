import {type Client} from '@atproto/lex'

import {type FeedTunerFn} from '#/lib/api/FeedTuner'
import {type FeedParams} from '#/state/queries/LegacyPostFeedQuery'
import {type app} from '#/lexicons'
import {type FeedAPIResponse} from './types'

type Source = {queue: app.bsky.feed.defs.FeedViewPost[]; hasMore: boolean}
export interface MergeFeedAPI {
  following: Source
  customFeeds: Source[]
  reset(): void
  peekLatest(): Promise<app.bsky.feed.defs.FeedViewPost>
  fetch(params: {
    cursor: string | undefined
    limit: number
  }): Promise<FeedAPIResponse>
}
export declare function MergeFeedAPI(params: {
  client: Client
  feedParams: FeedParams
  feedTuners: FeedTunerFn[]
  userInterests?: string
}): MergeFeedAPI
