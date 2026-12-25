import {
  type SavedFeedItem,
  useGetPopularFeedsQuery,
  useSavedFeeds,
  useSearchPopularFeedsMutation,
} from '#/state/queries/feedQueries'
import {type app} from '#/lexicons'
export type FlatlistSlice =
  | {
      type: 'error'
      key: string
      error: string
    }
  | {
      type: 'savedFeedsHeader'
      key: string
    }
  | {
      type: 'savedFeedPlaceholder'
      key: string
    }
  | {
      type: 'savedFeedNoResults'
      key: string
    }
  | {
      type: 'savedFeed'
      key: string
      savedFeed: SavedFeedItem
    }
  | {
      type: 'savedFeedsLoadMore'
      key: string
    }
  | {
      type: 'popularFeedsHeader'
      key: string
    }
  | {
      type: 'popularFeedsLoading'
      key: string
    }
  | {
      type: 'popularFeedsNoResults'
      key: string
    }
  | {
      type: 'popularFeed'
      key: string
      feedUri: string
      feed: app.bsky.feed.defs.GeneratorView
    }
  | {
      type: 'popularFeedsLoadingMore'
      key: string
    }
  | {
      type: 'noFollowingFeed'
      key: string
    }

type SavedResult = ReturnType<typeof useSavedFeeds>
type PopularResult = ReturnType<typeof useGetPopularFeedsQuery>
type SearchResult = ReturnType<typeof useSearchPopularFeedsMutation>
export type Input = {
  hasSession: boolean
  savedFeeds: SavedResult['data']
  isSavedFeedsPlaceholder: boolean
  savedFeedsError: SavedResult['error']
  popularFeeds: PopularResult['data']
  isPopularFeedsFetching: boolean
  popularFeedsError: PopularResult['error']
  isPopularFeedsFetchingNextPage: boolean
  searchResults: SearchResult['data']
  isSearchPending: boolean
  searchError: SearchResult['error']
  isUserSearching: boolean
}
export function build(input: Input): FlatlistSlice[]
