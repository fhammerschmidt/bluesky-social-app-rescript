import {createElement as mockCreateElement, type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {FeedsScreen} from '../../Feeds'
import {type FlatlistSlice, type Input} from '../feedsListSlices'
type ListProps = {
  data: FlatlistSlice[]
  keyExtractor: (item: FlatlistSlice) => string
  onRefresh?: () => Promise<void>
  onEndReached: () => void
  children?: React.ReactNode
}
let mockInput: Input
let mockList: ListProps
let mockTrace: string[] = []
const mockRefetchSaved = () => {
  mockTrace.push('refresh saved')
  return Promise.resolve()
}
const mockRefetchPopular = () => {
  mockTrace.push('refresh popular')
  return Promise.resolve()
}
const mockFetchNext = () => {
  mockTrace.push('next page')
  return Promise.resolve()
}
const mockSearch = () => mockTrace.push('search')
const mockReset = () => mockTrace.push('reset')
const mockOpen = () => mockTrace.push('compose')
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    palette: {white: '#fff'},
    atoms: {border_contrast_low: {borderColor: '#ddd'}, text: {color: '#222'}},
  }),
}))
jest.mock('#/lib/hooks/usePalette', () => ({
  usePalette: () => ({
    border: {borderColor: '#ccc'},
    textLight: {color: '#888'},
  }),
}))
jest.mock('#/lib/hooks/useWebMediaQueries', () => ({
  useWebMediaQueries: () => ({isMobile: true}),
}))
jest.mock('#/lib/hooks/useOpenComposer', () => ({
  useOpenComposer: () => ({openComposer: mockOpen}),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockInput.hasSession}),
}))
jest.mock('#/state/queries/feedQueries', () => ({
  useSavedFeeds: () => ({
    get data() {
      mockTrace.push('saved.data')
      return mockInput.savedFeeds
    },
    get isPlaceholderData() {
      mockTrace.push('saved.isPlaceholderData')
      return mockInput.isSavedFeedsPlaceholder
    },
    get error() {
      mockTrace.push('saved.error')
      return mockInput.savedFeedsError
    },
    get refetch() {
      mockTrace.push('saved.refetch')
      return mockRefetchSaved
    },
  }),
  useGetPopularFeedsQuery: () => ({
    get data() {
      mockTrace.push('popular.data')
      return mockInput.popularFeeds
    },
    get isFetching() {
      mockTrace.push('popular.isFetching')
      return mockInput.isPopularFeedsFetching
    },
    get error() {
      mockTrace.push('popular.error')
      return mockInput.popularFeedsError
    },
    get refetch() {
      mockTrace.push('popular.refetch')
      return mockRefetchPopular
    },
    get fetchNextPage() {
      mockTrace.push('popular.fetchNextPage')
      return mockFetchNext
    },
    get isFetchingNextPage() {
      mockTrace.push('popular.isFetchingNextPage')
      return mockInput.isPopularFeedsFetchingNextPage
    },
    get hasNextPage() {
      mockTrace.push('popular.hasNextPage')
      return true
    },
  }),
  useSearchPopularFeedsMutation: () => ({
    get data() {
      mockTrace.push('search.data')
      return mockInput.searchResults
    },
    get mutate() {
      mockTrace.push('search.mutate')
      return mockSearch
    },
    get reset() {
      mockTrace.push('search.reset')
      return mockReset
    },
    get isPending() {
      mockTrace.push('search.isPending')
      return mockInput.isSearchPending
    },
    get error() {
      mockTrace.push('search.error')
      return mockInput.searchError
    },
  }),
}))
jest.mock('#/view/com/util/List', () => ({
  List: (p: ListProps) => {
    mockList = p
    return mockCreateElement(
      MockView,
      {},
      p.data.map(item =>
        mockCreateElement(MockText, {key: p.keyExtractor(item)}, item.type),
      ),
    )
  },
}))
jest.mock('#/components/Layout', () => ({
  Screen: MockView,
  Center: MockView,
  Header: {
    Outer: MockView,
    BackButton: () => null,
    Content: MockView,
    TitleText: MockText,
    Slot: MockView,
  },
}))
jest.mock('#/components/Link', () => ({
  Link: ({children}: PropsWithChildren) =>
    mockCreateElement(MockView, {}, children),
}))
jest.mock('#/components/Button', () => ({ButtonIcon: () => null}))
jest.mock('#/view/com/util/fab/FAB', () => ({FAB: () => null}))
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: () => null,
}))
jest.mock('#/view/com/util/text/Text', () => ({Text: MockText}))
jest.mock('#/components/FeedCard', () => ({Default: () => null}))
jest.mock('#/components/ListCard', () => ({}))
jest.mock('#/components/FeedCardSkeleton', () => ({
  FeedCardListSkeleton: () => null,
}))
jest.mock('#/components/forms/SearchInput', () => ({SearchInput: () => null}))
jest.mock('#/components/IconCircle', () => ({IconCircle: () => null}))
jest.mock('#/components/Divider', () => ({Divider: () => null}))
jest.mock('#/screens/Feeds/NoFollowingFeed', () => ({
  NoFollowingFeed: () => null,
}))
jest.mock('#/screens/Feeds/NoSavedFeedsOfAnyType', () => ({
  NoSavedFeedsOfAnyType: () => null,
}))
jest.mock('#/components/icons/SvgIconEditBig', () => ({
  EditBig_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconFilterTimeline', () => ({
  FilterTimeline_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconListMagnifyingGlass', () => ({
  ListMagnifyingGlass_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconListSparkle', () => ({
  ListSparkle_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconSettingsGear2', () => ({
  SettingsGear2_Stroke2_Corner0_Rounded: () => null,
}))
const base: Input = {
  hasSession: true,
  savedFeeds: undefined,
  isSavedFeedsPlaceholder: false,
  savedFeedsError: null,
  popularFeeds: undefined,
  isPopularFeedsFetching: false,
  popularFeedsError: null,
  isPopularFeedsFetchingNextPage: false,
  searchResults: undefined,
  isSearchPending: false,
  searchError: null,
  isUserSearching: false,
}
const scenarios: Partial<Input>[] = [
  {},
  {isSavedFeedsPlaceholder: true, savedFeeds: {count: 0, feeds: []}},
  {isSavedFeedsPlaceholder: true, savedFeeds: {count: 3, feeds: []}},
  {hasSession: false, isPopularFeedsFetching: true},
  {
    savedFeedsError: new Error('saved broke'),
    popularFeedsError: new Error('popular broke'),
  },
  {
    popularFeeds: {pageParams: [undefined], pages: [{feeds: []}]},
    isPopularFeedsFetchingNextPage: true,
  },
]
async function run(Component: typeof FeedsScreen, scenario: Partial<Input>) {
  mockTrace = []
  mockInput = {...base, ...scenario}
  const i18n = setupI18n({locale: 'en', messages: {en: {}}})
  const view = () =>
    mockCreateElement(
      I18nProvider,
      {i18n},
      mockCreateElement(Component, {} as Parameters<typeof FeedsScreen>[0]),
    )
  const screen = render(view())
  const data = mockList.data
  const keys = data.map(mockList.keyExtractor)
  const initialTrace = mockTrace.slice()
  screen.rerender(view())
  const stable = data === mockList.data
  mockTrace = []
  act(() => mockList.onEndReached())
  const reached = mockTrace.slice()
  mockTrace = []
  await act(async () => {
    await mockList.onRefresh?.()
  })
  const refresh = mockTrace.filter(t => t.startsWith('refresh'))
  screen.unmount()
  return {data, keys, initialTrace, stable, reached, refresh}
}
it('passes the original list slices to the mounted Feeds screen and preserves memoization and pagination', async () => {
  const expected = [
    [
      'savedFeedsHeader',
      'savedFeedNoResults',
      'popularFeedsHeader',
      'popularFeedsNoResults',
    ],
    [
      'savedFeedsHeader',
      ...Array.from({length: 8}, (_, i) => 'savedFeedPlaceholder' + i),
    ],
    [
      'savedFeedsHeader',
      'savedFeedPlaceholder0',
      'savedFeedPlaceholder1',
      'savedFeedPlaceholder2',
      'popularFeedsHeader',
      'popularFeedsNoResults',
    ],
    ['popularFeedsHeader', 'popularFeedsLoading'],
    [
      'savedFeedsHeader',
      'savedFeedsError',
      'popularFeedsHeader',
      'popularFeedsError',
    ],
    [
      'savedFeedsHeader',
      'savedFeedNoResults',
      'popularFeedsHeader',
      'popularFeedsLoadingMore',
    ],
  ]
  for (const [i, scenario] of scenarios.entries()) {
    const result = await run(FeedsScreen, scenario)
    expect(result.keys).toEqual(expected[i])
    expect(result.stable).toBe(true)
    expect(result.initialTrace).toEqual([
      'saved.data',
      'saved.isPlaceholderData',
      'saved.error',
      'saved.refetch',
      'popular.data',
      'popular.isFetching',
      'popular.error',
      'popular.refetch',
      'popular.fetchNextPage',
      'popular.isFetchingNextPage',
      'popular.hasNextPage',
      'search.data',
      'search.mutate',
      'search.reset',
      'search.isPending',
      'search.error',
    ])
    expect(result.reached).toEqual(i === 3 || i === 4 ? [] : ['next page'])
    expect(result.refresh).toEqual(['refresh saved', 'refresh popular'])
  }
})
