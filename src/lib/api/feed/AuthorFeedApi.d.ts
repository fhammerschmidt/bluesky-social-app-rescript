import {type Client, type XrpcRequestParams} from '@atproto/lex'

import {type app} from '#/lexicons'
import {type FeedAPIResponse} from './types'

type Params = XrpcRequestParams<typeof app.bsky.feed.getAuthorFeed.main>

export interface AuthorFeedAPI {
  peekLatest(): Promise<app.bsky.feed.defs.FeedViewPost>
  fetch(params: {
    cursor: string | undefined
    limit: number
    signal?: AbortSignal
  }): Promise<FeedAPIResponse>
}
export declare function AuthorFeedAPI(opts: {
  client: Client
  feedParams: Params
}): AuthorFeedAPI
