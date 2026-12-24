import {
  type InfiniteData,
  type UseInfiniteQueryResult,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import {type FeedSourceInfo} from './feedSourceInfo'
export {
  type FeedSourceFeedInfo,
  type FeedSourceInfo,
  feedSourceInfoQueryKey,
  type FeedSourceListInfo,
  getAvatarTypeFromUri,
  getFeedTypeFromUri,
  hydrateFeedGenerator,
  hydrateList,
  isFeedSourceFeedInfo,
  precacheFeedFromGeneratorView,
  precacheList,
  useFeedSourceInfoQuery,
} from './feedSourceInfo'
export const KNOWN_AUTHED_ONLY_FEEDS: string[]
export const FEED_INFO_RQKEY_ROOT: 'feed-info'
type GetPopularFeedsOptions = {limit?: number; enabled?: boolean}
type PopularPage = app.bsky.unspecced.getPopularFeedGenerators.$OutputBody
export function createGetPopularFeedsQueryKey(
  options?: GetPopularFeedsOptions,
): (string | number | undefined)[]
export function useGetPopularFeedsQuery(
  options?: GetPopularFeedsOptions,
): UseInfiniteQueryResult<InfiniteData<PopularPage>>
export function useSearchPopularFeedsMutation(): UseMutationResult<
  app.bsky.feed.defs.GeneratorView[],
  Error,
  string
>
export function createPopularFeedsSearchQueryKey(query: string): string[]
export function usePopularFeedsSearch(options: {
  query: string
  enabled?: boolean
}): UseInfiniteQueryResult<InfiniteData<PopularPage>>
export type SavedFeedSourceInfo = FeedSourceInfo & {
  savedFeed: app.bsky.actor.defs.SavedFeed
}

export type SavedFeedItem =
  | {
      type: 'feed'
      config: app.bsky.actor.defs.SavedFeed
      view: app.bsky.feed.defs.GeneratorView
    }
  | {
      type: 'list'
      config: app.bsky.actor.defs.SavedFeed
      view: app.bsky.graph.defs.ListView
    }
  | {
      type: 'timeline'
      config: app.bsky.actor.defs.SavedFeed
      view: undefined
    }

export function usePinnedFeedsInfos(): UseQueryResult<SavedFeedSourceInfo[]>
export function useSavedFeeds(): UseQueryResult<{
  count: number
  feeds: SavedFeedItem[]
}>
export function useFeedInfo(
  uri: string | undefined,
): UseQueryResult<FeedSourceInfo | null>
