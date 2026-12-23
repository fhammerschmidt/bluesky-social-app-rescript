import {type useAnalytics} from '#/analytics'
import type * as bsky from '#/types/bsky'
import {type SearchFilters} from './searchParams'
export function useHistory(
  ax: ReturnType<typeof useAnalytics>,
  did: string | undefined,
): {
  termHistory: string[]
  accountHistory: string[]
  accountHistoryProfiles?: {profiles: bsky.profile.AnyProfileView[]}
  updateSearchHistory: (q: string, filters?: SearchFilters) => void
  updateProfileHistory: (profile: bsky.profile.AnyProfileView) => void
  deleteSearchHistoryItem: (item: string) => void
  deleteProfileHistoryItem: (profile: bsky.profile.AnyProfileView) => void
  clearAllHistory: () => void
}
