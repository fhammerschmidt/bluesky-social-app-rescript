import {type Client, type XrpcRequestParams} from '@atproto/lex'

import {type app} from '#/lexicons'
import {type FeedAPIResponse} from './types'

type Params = {
  client: Client
  feedParams: XrpcRequestParams<typeof app.bsky.feed.getFeed.main>
  userInterests?: string
}
export interface CustomFeedAPI {
  peekLatest(): Promise<app.bsky.feed.defs.FeedViewPost>
  fetch(params: {
    cursor: string | undefined
    limit: number
    signal?: AbortSignal
  }): Promise<FeedAPIResponse>
}
export declare function CustomFeedAPI(opts: Params): CustomFeedAPI
export declare function FollowingV2CustomFeedAPI(opts: Params): CustomFeedAPI
