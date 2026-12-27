import {type AtUriString} from '@atproto/syntax'
import {type ModerationDecision} from '@bsky/sdk/moderation'
import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
} from '@tanstack/react-query'

import {type FeedAPI, type ReasonFeedSource} from '#/lib/api/feed/types'
import {
  type FeedPostNumbering,
  type ValidFeedPostNumbering,
} from '#/lib/api/FeedSlice'
import {type FeedTuner} from '#/lib/api/FeedTuner'
import {type app} from '#/lexicons'
type ActorDid = string
export type AuthorFilter =
  | 'posts_with_replies'
  | 'posts_and_replies_only'
  | 'posts_no_replies'
  | 'posts_and_author_threads'
  | 'posts_with_media'
  | 'posts_with_video'
type FeedUri = string
type ListUri = string
type PostsUriList = string

export type FeedDescriptor =
  | 'following'
  | `author|${ActorDid}|${AuthorFilter}`
  | `feedgen|${FeedUri}`
  | `likes|${ActorDid}`
  | `list|${ListUri}`
  | `posts|${PostsUriList}`
  | 'demo'
export interface FeedParams {
  mergeFeedEnabled?: boolean
  mergeFeedSources?: string[]
  feedCacheKey?: 'discover' | 'explore' | undefined
}

export const RQKEY_ROOT: 'post-feed'
export function RQKEY(
  feedDesc: FeedDescriptor,
  params?: FeedParams,
): [string, FeedDescriptor, FeedParams]

export interface FeedPostSliceItem {
  _reactKey: string
  uri: AtUriString
  post: app.bsky.feed.defs.PostView
  record: app.bsky.feed.post.Main
  postNumbering?: FeedPostNumbering
  moderation: ModerationDecision
  parentAuthor?: app.bsky.actor.defs.ProfileViewBasic
  isParentBlocked?: boolean
  isParentNotFound?: boolean
}

export interface FeedPostSlice {
  _isFeedPostSlice: boolean
  _reactKey: string
  items: FeedPostSliceItem[]
  isIncompleteThread: boolean
  isFallbackMarker: boolean
  feedContext: string | undefined
  reqId: string | undefined
  feedPostUri: string
  reason?:
    | app.bsky.feed.defs.ReasonRepost
    | app.bsky.feed.defs.ReasonPin
    | ReasonFeedSource
    | {[k: string]: unknown; $type: string}
}

export interface FeedPageUnselected {
  api: FeedAPI
  cursor: string | undefined
  feed: app.bsky.feed.defs.FeedViewPost[]
  fetchedAt: number
}

export interface FeedPage {
  api: FeedAPI
  tuner: FeedTuner
  cursor: string | undefined
  slices: FeedPostSlice[]
  fetchedAt: number
}

export function usePostFeedQuery(
  feedDesc: FeedDescriptor,
  params?: FeedParams,
  opts?: {enabled?: boolean; ignoreFilterFor?: string},
): UseInfiniteQueryResult<InfiniteData<FeedPage>, Error> & {
  isPageFillLimited: boolean
}
export function pollLatest(
  page: FeedPage | undefined,
): Promise<boolean | undefined>
export function resetPostsFeedQueries(
  queryClient: QueryClient,
  timeout?: number,
): void
export function resetProfilePostsQueries(
  queryClient: QueryClient,
  did: string,
  timeout?: number,
): void
export function isFeedPostSlice(v: unknown): v is FeedPostSlice
export function findAllPostsInQueryData(
  queryClient: QueryClient,
  uri: string,
): Generator<app.bsky.feed.defs.PostView, undefined>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileViewBasic, undefined>
export function findPostNumberingInQueryData(
  queryClient: QueryClient,
  uri: string,
): ValidFeedPostNumbering | undefined
