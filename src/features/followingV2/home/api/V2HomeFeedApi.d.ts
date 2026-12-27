import {type Client} from '@atproto/lex'

import {type app} from '#/lexicons'
import {type FeedAPIResponse, type FeedSource} from './types'

export declare const FALLBACK_MARKER_POST: app.bsky.feed.defs.FeedViewPost
export interface HomeFeedAPI {
  peekLatest(options?: {
    source?: FeedSource
  }): Promise<app.bsky.feed.defs.FeedViewPost>
  fetch(params: {
    cursor: string | undefined
    since?: string
    source?: FeedSource
    limit: number
  }): Promise<FeedAPIResponse>
}
export declare function HomeFeedAPI(params: {
  client: Client
  userInterests?: string
}): HomeFeedAPI
