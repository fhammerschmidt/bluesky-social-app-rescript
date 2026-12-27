import {type Client} from '@atproto/lex'

import {type app} from '#/lexicons'
import {type FeedAPIResponse} from './types'

export interface FollowingFeedAPI {
  peekLatest(): Promise<app.bsky.feed.defs.FeedViewPost>
  fetch(params: {
    cursor: string | undefined
    since?: string
    limit: number
    signal?: AbortSignal
  }): Promise<FeedAPIResponse>
}
export declare function FollowingFeedAPI(opts: {
  client: Client
}): FollowingFeedAPI
