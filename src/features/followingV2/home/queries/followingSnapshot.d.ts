import {type JsonValue} from '@atproto/lex'
import {type PersistedClient} from '@tanstack/react-query-persist-client'

import {type FeedPageUnselected, type PostFeedData} from './postFeed'
export const followingSnapshotVersion: 1
export const followingSnapshotMaxPages: 3
export const followingSnapshotMaxBytes: number
export const followingSnapshotQueryKey: [string, string, Record<string, never>]
type SnapshotPage = Omit<FeedPageUnselected, 'feed'> & {feed: JsonValue[]}
export type FollowingSnapshot = {
  version: number
  pages: SnapshotPage[]
  /** JSON has no undefined, so the top page's param reads back as null. */
  pageParams: Array<PostFeedData['pageParams'][number] | null>
}
export function isFollowingSnapshotQuery(query: {queryHash: string}): boolean
export function saveFollowingSnapshot(client: PersistedClient): PersistedClient
export function loadFollowingSnapshot(
  client: PersistedClient,
  options?: {restore?: boolean},
): PersistedClient
export function selectFollowingSnapshot(
  data: PostFeedData,
): FollowingSnapshot | undefined
export function readFollowingSnapshot(
  snapshot: unknown,
): PostFeedData | undefined
