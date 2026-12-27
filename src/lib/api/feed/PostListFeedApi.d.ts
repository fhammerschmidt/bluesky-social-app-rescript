import {type Client} from '@atproto/lex'
import {type AtUriString} from '@atproto/syntax'

import {type app} from '#/lexicons'
import {type FeedAPIResponse} from './types'

export interface PostListFeedAPI {
  peekLatest(): Promise<app.bsky.feed.defs.FeedViewPost>
  fetch(params: {cursor: string | undefined}): Promise<FeedAPIResponse>
}
export declare function PostListFeedAPI(opts: {
  client: Client
  feedParams: {uris: AtUriString[]}
}): PostListFeedAPI
