import {type app} from '#/lexicons'

export interface FeedAPIResponse {
  cursor?: string
  feed: app.bsky.feed.defs.FeedViewPost[]
}

export interface FeedAPI {
  peekLatest(): Promise<app.bsky.feed.defs.FeedViewPost>
  fetch({
    cursor,
    limit,
    signal,
  }: {
    cursor: string | undefined
    limit: number
    signal?: AbortSignal
  }): Promise<FeedAPIResponse>
}

export {isReasonFeedSource, type ReasonFeedSource} from './FeedApiTypes'
