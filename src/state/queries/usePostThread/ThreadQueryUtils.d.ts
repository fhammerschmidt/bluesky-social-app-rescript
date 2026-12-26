import {type AtUri} from '@atproto/syntax'

import {
  type ApiThreadItem,
  type ThreadItem,
  type TraversalMetadata,
} from '#/state/queries/usePostThread/types'
import {type app} from '#/lexicons'

export function getThreadgateRecord(
  view: app.bsky.unspecced.getPostThreadV2.$OutputBody['threadgate'],
): app.bsky.feed.threadgate.Main | undefined
export function getRootPostAtUri(
  post: app.bsky.feed.defs.PostView,
): AtUri | undefined
export function getPostRecord(
  post: app.bsky.feed.defs.PostView,
): app.bsky.feed.post.Main
export function getTraversalMetadata(params: {
  item: ApiThreadItem
  prevItem?: ApiThreadItem
  nextItem?: ApiThreadItem
  parentMetadata?: TraversalMetadata
}): TraversalMetadata
export function storeTraversalMetadata(
  metadatas: Map<string, TraversalMetadata>,
  metadata: TraversalMetadata,
): void
export function getThreadPostUI(
  metadata: TraversalMetadata,
): Extract<ThreadItem, {type: 'threadPost'}>['ui']
export function getThreadPostNoUnauthenticatedUI(params: {
  depth: number
  prevItemDepth?: number
  nextItemDepth?: number
}): Extract<ThreadItem, {type: 'threadPostNoUnauthenticated'}>['ui']
