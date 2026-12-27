import {type Client, type XrpcRequestParams} from '@atproto/lex'

import {type app} from '#/lexicons'
import {type FeedAPIResponse} from './types'

type Params = XrpcRequestParams<typeof app.bsky.feed.getListFeed.main>

export interface ListFeedAPI {
  peekLatest(): Promise<app.bsky.feed.defs.FeedViewPost>
  fetch(params: {
    cursor: string | undefined
    limit: number
    signal?: AbortSignal
  }): Promise<FeedAPIResponse>
}
export declare function ListFeedAPI(opts: {
  client: Client
  feedParams: Params
}): ListFeedAPI
