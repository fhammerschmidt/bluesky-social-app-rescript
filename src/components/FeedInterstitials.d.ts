import {type ComponentType} from 'react'

import {type FeedDescriptor} from '#/state/queries/LegacyPostFeedQuery'
import type * as bsky from '#/types/bsky'

export const SuggestedFollowPlaceholder: ComponentType<{}>
export const SuggestedFeedsCardPlaceholder: ComponentType<{}>
export const SuggestedFollows: ComponentType<{feed: FeedDescriptor}>
export const SuggestedFollowsProfile: ComponentType<{did: string}>
export const SuggestedFollowsHome: ComponentType<{}>
export const ProfileGrid: ComponentType<{
  isSuggestionsLoading: boolean
  profiles: {actor: bsky.profile.AnyProfileView; recId?: string}[]
  recId?: string
  totalProfileCount?: number
  error: Error | null
  viewContext: 'profile' | 'profileHeader' | 'feed'
  onDismiss?: (did: string) => void
  isVisible?: boolean
  onRequestHide?: () => void
}>
export const SuggestedFeeds: ComponentType<{}>
export const ProgressGuide: ComponentType<{}>
