import {type FeedAPI} from '#/features/followingV2/home/api/types'
import {
  type FeedDescriptor,
  type FeedPageUnselected,
  type RQPageParam,
} from './postFeed'
export function usePostFeedFetcher(feedDesc: FeedDescriptor): {
  createFeedApi: () => FeedAPI
  fetchPage: (
    pageParam: RQPageParam,
    options?: {since?: string; limit?: number},
  ) => Promise<FeedPageUnselected>
}
