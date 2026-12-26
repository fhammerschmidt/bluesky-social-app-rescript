import {type AtUriString} from '@atproto/syntax'
import {type QueryClient} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import {type Shadow} from './types'
export type {Shadow} from './types'

export interface PostShadow {
  likeUri: AtUriString | 'pending' | undefined
  repostUri: AtUriString | 'pending' | undefined
  isDeleted: boolean
  embed:
    app.bsky.embed.record.View | app.bsky.embed.recordWithMedia.View | undefined
  pinned: boolean
  optimisticReplyCount: number | undefined
  bookmarked: boolean | undefined
  edit:
    | {
        cid: app.bsky.feed.defs.PostView['cid']
        record: app.bsky.feed.defs.PostView['record']
        editedAt: NonNullable<app.bsky.feed.defs.PostView['editedAt']>
        embed: app.bsky.feed.defs.PostView['embed']
      }
    | undefined
}
export const POST_TOMBSTONE: unique symbol
export function dangerousGetPostShadow(
  post: app.bsky.feed.defs.PostView,
): Partial<PostShadow> | undefined
export function getShadowedPost(
  post: app.bsky.feed.defs.PostView,
): Shadow<app.bsky.feed.defs.PostView> | typeof POST_TOMBSTONE
export function usePostShadow(
  post: app.bsky.feed.defs.PostView,
): Shadow<app.bsky.feed.defs.PostView> | typeof POST_TOMBSTONE
export function getShadowedPostRecord<Record extends app.bsky.feed.post.Main>(
  post: Shadow<app.bsky.feed.defs.PostView>,
  record: Record,
): Record
export function updatePostShadow(
  queryClient: QueryClient,
  uri: string,
  value: Partial<PostShadow>,
): void
