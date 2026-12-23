import type {ReactElement} from 'react'

import type * as bsky from '#/types/bsky'
export function SearchHistory(props: {
  searchHistory: string[]
  selectedProfiles: bsky.profile.AnyProfileView[]
  onItemClick: (item: string) => void
  onProfileClick: (profile: bsky.profile.AnyProfileView) => void
  onRemoveItemClick: (item: string) => void
  onRemoveProfileClick: (profile: bsky.profile.AnyProfileView) => void
  onClearAll: () => void
}): ReactElement
