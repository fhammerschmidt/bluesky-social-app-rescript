import {type FeedSourceInfo} from '#/state/queries/feedQueries'
import {type FeedItem} from '#/features/feedFeedback/FeedFeedback'
import {type app} from '#/lexicons'

export type PostSource = {
  post: app.bsky.feed.defs.FeedViewPost
  feedSourceInfo?: FeedSourceInfo
}
export function stashPostSource(source: PostSource): void
export function usePostSource(uri: string): PostSource | undefined
export function feedItemFromPostSource(source: PostSource): FeedItem
