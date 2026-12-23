import type {TextInput} from 'react-native'
import type {useRoute} from '@react-navigation/native'
import type {useQueryClient} from '@tanstack/react-query'
import type {ComponentRef, Dispatch, RefObject, SetStateAction} from 'react'

import type {
  CommonNavigatorParams,
  NavigationProp,
  SearchParams as RouteSearchParams,
} from '#/lib/routes/types'
import type {useAnalytics} from '#/analytics'
import type * as bsky from '#/types/bsky'
import type {SearchFilters} from './searchParams'
export function useActions(props: {
  ax: ReturnType<typeof useAnalytics>
  navigation: NavigationProp<CommonNavigatorParams, 'Search' | 'ProfileSearch'>
  route: ReturnType<typeof useRoute>
  textInput: RefObject<ComponentRef<typeof TextInput> | null>
  searchTextRef: RefObject<string>
  filters: SearchFilters
  queryClient: ReturnType<typeof useQueryClient>
  updateSearchText: (text: string) => void
  setShowAutocomplete: Dispatch<SetStateAction<boolean>>
  updateSearchHistory: (item: string, filters?: SearchFilters) => void
  updateProfileHistory: (profile: bsky.profile.AnyProfileView) => void
}): {
  onPressClearQuery: () => void
  onChangeText: (text: string) => void
  onPressCancelSearch: () => void
  onSubmit: (source: 'typed' | 'autocomplete') => () => void
  onSubmitAdvanced: (text: string, filters: SearchFilters) => void
  onAutocompleteResultPress: () => void
  handleHistoryItemClick: (item: string) => void
  handleProfileClick: (profile: bsky.profile.AnyProfileView) => void
  onSelectProfile: (
    profile: bsky.profile.AnyProfileView,
    position: number,
  ) => void
  onSelectSearch: (value: string) => void
  onSoftReset: () => void
  onSearchInputFocus: () => void
  focusSearchInput: (tab?: RouteSearchParams['tab']) => void
}
