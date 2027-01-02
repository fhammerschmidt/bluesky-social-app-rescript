import {type MessageDescriptor} from '@lingui/core'

import {type FeedPreviewItem} from '#/state/queries/ExploreFeedPreviews'
import {type useGetPopularFeedsQuery} from '#/state/queries/feedQueries'
import {type SuggestedStarterPacksData} from '#/state/queries/SuggestedStarterPacksQueries'
import {type useGetSuggestedFeedsQuery} from '#/state/queries/trending/useGetSuggestedFeedsQuery'
import {type useGetSuggestedUsersForExploreQuery} from '#/state/queries/trending/useGetSuggestedUsersForExploreQuery'
import {type ExploreScreenItems} from './Explore'

type Translate = (descriptor: MessageDescriptor) => string
type SuggestedUsers = ReturnType<
  typeof useGetSuggestedUsersForExploreQuery
>['data']
type SuggestedFeeds = ReturnType<typeof useGetSuggestedFeedsQuery>['data']
type PopularFeeds = ReturnType<typeof useGetPopularFeedsQuery>['data']

export function topBorder(): ExploreScreenItems
export function trendingTopics(): ExploreScreenItems
export function suggestedFollows(input: {
  translate: Translate
  moderationAvailable: boolean
  suggestedUsers: SuggestedUsers
  loading: boolean
  error: unknown
  selectedInterest: string | null
  useFullExperience: boolean
}): ExploreScreenItems[]
export function suggestedFeeds(input: {
  translate: Translate
  useFullExperience: boolean
  suggestedFeeds: SuggestedFeeds
  feeds: PopularFeeds
  preferencesAvailable: boolean
  suggestedFeedsError: unknown
  preferencesError: unknown
  feedsError: unknown
  hasNextFeedsPage: boolean
  hasPressedLoadMoreFeeds: boolean
  isLoadingMoreFeeds: boolean
  onLoadMoreFeeds: () => Promise<void>
}): ExploreScreenItems[]
export function suggestedPacks(input: {
  translate: Translate
  suggestedPacks: SuggestedStarterPacksData | undefined
  loading: boolean
  error: unknown
}): ExploreScreenItems[]
export function feedPreviews(
  items: FeedPreviewItem[],
  fetching: boolean,
): ExploreScreenItems[]
export function interestsNux(show: boolean): ExploreScreenItems[]
export function items(sections: {
  topBorder: ExploreScreenItems
  interestsNux: ExploreScreenItems[]
  trendingTopics: ExploreScreenItems
  suggestedFollows: ExploreScreenItems[]
  suggestedFeeds: ExploreScreenItems[]
  suggestedPacks: ExploreScreenItems[]
  feedPreviews: ExploreScreenItems[]
  useFullExperience: boolean
}): ExploreScreenItems[]
export function stickyHeaderIndices(items: ExploreScreenItems[]): number[]
