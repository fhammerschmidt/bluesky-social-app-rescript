import {type RichText} from '@bsky/sdk/richtext'
import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import {type FeedDescriptor} from './LegacyPostFeedQuery'
export type FeedSourceFeedInfo = {
  type: 'feed'
  view?: app.bsky.feed.defs.GeneratorView
  uri: string
  feedDescriptor: FeedDescriptor
  route: {
    href: string
    name: string
    params: Record<string, string>
  }
  cid: string
  avatar: string | undefined
  displayName: string
  description: RichText
  creatorDid: string
  creatorHandle: string
  likeCount: number | undefined
  acceptsInteractions?: boolean
  likeUri: string | undefined
  contentMode: app.bsky.feed.defs.GeneratorView['contentMode']
}

export type FeedSourceListInfo = {
  type: 'list'
  view?: app.bsky.graph.defs.ListView
  uri: string
  feedDescriptor: FeedDescriptor
  route: {
    href: string
    name: string
    params: Record<string, string>
  }
  cid: string
  avatar: string | undefined
  displayName: string
  description: RichText
  creatorDid: string
  creatorHandle: string
  contentMode: undefined
}

export type FeedSourceInfo = FeedSourceFeedInfo | FeedSourceListInfo

export function isFeedSourceFeedInfo(
  feed: FeedSourceInfo,
): feed is FeedSourceFeedInfo
export function feedSourceInfoQueryKey(props: {uri: string}): string[]
export function hydrateFeedGenerator(
  view: app.bsky.feed.defs.GeneratorView,
): FeedSourceInfo
export function hydrateList(view: app.bsky.graph.defs.ListView): FeedSourceInfo
export function getFeedTypeFromUri(uri: string): 'feed' | 'list'
export function getAvatarTypeFromUri(uri: string): 'algo' | 'list'
export function useFeedSourceInfoQuery(props: {
  uri: string
}): UseQueryResult<FeedSourceInfo>
export function precacheFeed(client: QueryClient, feed: FeedSourceInfo): void
export function precacheList(
  client: QueryClient,
  list: app.bsky.graph.defs.ListView,
): void
export function precacheFeedFromGeneratorView(
  client: QueryClient,
  view: app.bsky.feed.defs.GeneratorView,
): void
