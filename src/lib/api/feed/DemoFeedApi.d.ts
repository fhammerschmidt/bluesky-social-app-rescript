import {type Client} from '@atproto/lex'

import {type app} from '#/lexicons'
import {type FeedAPIResponse} from './types'

export interface DemoFeedAPI {
  peekLatest(): Promise<app.bsky.feed.defs.FeedViewPost>
  fetch(): Promise<FeedAPIResponse>
}
export declare function DemoFeedAPI(opts: {client: Client}): DemoFeedAPI
