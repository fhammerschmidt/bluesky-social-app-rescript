import {type ReasonFeedSource} from '#/lib/api/feed/types'
import {type app} from '#/lexicons'

export type FeedPostNumbering = Pick<
  app.bsky.feed.defs.FeedViewPost,
  'opThreadPostIndex' | 'opThreadPostCount'
>
export type ValidFeedPostNumbering = Required<FeedPostNumbering>
export interface FeedViewPostsSlice {
  _reactKey: string
  _feedPost: app.bsky.feed.defs.FeedViewPost
  items: {
    post: app.bsky.feed.defs.PostView
    record: app.bsky.feed.post.Main
    postNumbering: ValidFeedPostNumbering | undefined
    parentAuthor: app.bsky.actor.defs.ProfileViewBasic | undefined
    isParentBlocked: boolean
    isParentNotFound: boolean
  }[]
  isIncompleteThread: boolean
  isFallbackMarker: boolean
  isOrphan: boolean
  isThreadMuted: boolean
  rootUri: string
  feedPostUri: string
}
export function createSlices(
  feed: app.bsky.feed.defs.FeedViewPost[],
): FeedViewPostsSlice[]
export function feedContext(slice: FeedViewPostsSlice): string | undefined
export function reqId(slice: FeedViewPostsSlice): string | undefined
export function reason(
  slice: FeedViewPostsSlice,
): app.bsky.feed.defs.FeedViewPost['reason'] | ReasonFeedSource
