import {type Client} from '@atproto/lex'

import {type app} from '#/lexicons'
import {type FeedAPIResponse} from './types'

export declare const FALLBACK_MARKER_POST: app.bsky.feed.defs.FeedViewPost
export interface HomeFeedAPI {
  peekLatest(): Promise<app.bsky.feed.defs.FeedViewPost>
  fetch(params: {
    cursor: string | undefined
    limit: number
  }): Promise<FeedAPIResponse>
}
export declare function HomeFeedAPI(params: {
  client: Client
  userInterests?: string
}): HomeFeedAPI
