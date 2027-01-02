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
  renderItem: (p: {item: FlatlistSlice}) => React.ReactNode
  refreshing: boolean
  ref?: React.Ref<typeof mockMethods>
}
let mockInput: Input
let mockList: ListProps
let mockTrace: string[] = []
let mockRenderRows = false
let mockNative = true
let mockMobile = true
let mockHasNext = true
let mockSavedRefetch: () => Promise<unknown> = () => Promise.resolve()
let mockPopularRefetch: () => Promise<unknown> = () => Promise.resolve()
let mockScrollTrace: unknown[][] = []
let mockComposeTrace: unknown[] = []
const mockMethods = {
  scrollToIndex(this: unknown, options: unknown) {
    mockScrollTrace.push(['index', options, this === mockMethods])
  },
  scrollToOffset(this: unknown, options: unknown) {
    mockScrollTrace.push(['offset', options, this === mockMethods])
  },
}
type SearchProps = {
  value: string
  onChangeText: (text: string) => void
  onClearText: () => void
  onSubmitEditing: () => void
  onFocus: () => void
  onBlur: () => void
}
let mockSearchInput: SearchProps | undefined
let mockFab: () => void

const mockRefetchSaved = () => {
  mockTrace.push('refresh saved')
  return mockSavedRefetch()
}
const mockRefetchPopular = () => {
  mockTrace.push('refresh popular')
  return mockPopularRefetch()
}
const mockFetchNext = () => {
  mockTrace.push('next page')
  return Promise.resolve()
}
const mockSearch = (q: string) => {
  mockTrace.push('search:' + q)
}
const mockReset = () => mockTrace.push('reset')
const mockOpen = (params: unknown) => {
  mockTrace.push('compose')
  mockComposeTrace.push(params)
}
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
  useWebMediaQueries: () => ({isMobile: mockMobile}),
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
      return mockHasNext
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
    const R = jest.requireActual<typeof import('react')>('react')
    R.useImperativeHandle(p.ref, () => mockMethods, [])
    return mockCreateElement(
      MockView,
      {},
      p.data.map(item =>
        mockRenderRows
          ? mockCreateElement(
              jest.requireActual<typeof import('react')>('react').Fragment,
              {key: p.keyExtractor(item)},
              p.renderItem({item}),
            )
          : mockCreateElement(MockText, {key: p.keyExtractor(item)}, item.type),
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
jest.mock('#/view/com/util/fab/FAB', () => {
  const mockComponent = (p: {onPress: () => void}) => {
    mockFab = p.onPress
    return null
  }
  return {FAB: mockComponent, make: mockComponent}
})
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: () => null,
}))
jest.mock('#/view/com/util/text/Text', () => ({Text: MockText}))
jest.mock('#/components/FeedCard', () => {
  const make = () => null
  return {make, Default: make}
})
jest.mock('#/components/ListCard', () => ({}))
jest.mock('#/components/FeedCardSkeleton', () => {
  const make = () => null
  return {FeedCardListSkeleton: make, List$make: make}
})
jest.mock('#/components/forms/SearchInput', () => {
  const SearchInput = (p: SearchProps) => {
    mockSearchInput = p
    return mockCreateElement(MockText, {}, p.value)
  }
  return {SearchInput, make: SearchInput}
})
jest.mock('#/components/IconCircle', () => ({IconCircle: () => null}))
jest.mock('#/components/Divider', () => ({Divider: () => null}))
jest.mock('#/screens/Feeds/NoFollowingFeed', () => {
  const make = () => null
  return {make, NoFollowingFeed: make}
})
jest.mock('#/screens/Feeds/NoSavedFeedsOfAnyType', () => {
  const make = () => null
  return {make, NoSavedFeedsOfAnyType: make}
})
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
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('../feedsListRows', () => {
  const make = () => null
  return {
    FeedOrFollowing: make,
    OrFollowing$make: make,
    SavedFeedPlaceholder: make,
    Placeholder$make: make,
    FeedsSavedHeader: make,
    SavedHeader$make: make,
    FeedsAboutHeader: make,
    AboutHeader$make: make,
  }
})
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
  mockRenderRows = false
  mockNative = true
  mockMobile = true
  mockHasNext = true
  mockSavedRefetch = () => Promise.resolve()
  mockPopularRefetch = () => Promise.resolve()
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
function activeScreen(
  Component: typeof FeedsScreen,
  native: boolean,
  mobile: boolean,
) {
  mockTrace = []
  mockScrollTrace = []
  mockComposeTrace = []
  mockRenderRows = true
  mockNative = native
  mockMobile = mobile
  mockHasNext = true
  mockSearchInput = undefined
  mockSavedRefetch = () => Promise.resolve()
  mockPopularRefetch = () => Promise.resolve()
  mockInput = {
    ...base,
    savedFeeds: {
      count: 2,
      feeds: [
        {
          type: 'timeline',
          config: {
            id: 'following',
            type: 'timeline',
            value: 'following',
            pinned: true,
          },
          view: undefined,
        },
        {
          type: 'feed',
          config: {
            id: 'feed',
            type: 'feed',
            value: 'at://did:plc:a/app.bsky.feed.generator/test',
            pinned: false,
          },
          view: {
            uri: 'at://did:plc:a/app.bsky.feed.generator/test',
            displayName: 'Test',
          },
        },
      ] as unknown as NonNullable<Input['savedFeeds']>['feeds'],
    },
    popularFeeds: {pageParams: [undefined], pages: [{feeds: []}]},
  }
  const i18n = setupI18n({locale: 'en', messages: {en: {}}})
  const view = () =>
    mockCreateElement(
      I18nProvider,
      {i18n},
      mockCreateElement(Component, {} as Parameters<typeof FeedsScreen>[0]),
    )
  return {screen: render(view()), view}
}
function actionTrace() {
  return mockTrace.filter(
    x =>
      x.startsWith('search:') ||
      x.startsWith('refresh') ||
      x === 'reset' ||
      x === 'compose' ||
      x === 'next page',
  )
}
function interaction(
  Component: typeof FeedsScreen,
  native: boolean,
  mobile: boolean,
) {
  jest.useFakeTimers()
  const {screen, view} = activeScreen(Component, native, mobile)
  const results: unknown[] = []
  const snapshot = () => ({
    search: mockSearchInput?.value,
    keys: mockList.data.map(mockList.keyExtractor),
    refresh: mockList.onRefresh !== undefined,
    trace: actionTrace(),
    scrolls: mockScrollTrace.slice(),
    compose: mockComposeTrace.slice(),
  })
  try {
    expect(mockSearchInput).toBeDefined()
    mockTrace = []
    act(() => {
      mockSearchInput!.onFocus()
      mockSearchInput!.onBlur()
      mockFab()
    })
    results.push(snapshot())
    mockTrace = []
    act(() => mockSearchInput!.onChangeText('a'))
    results.push(snapshot())
    mockTrace = []
    act(() => mockSearchInput!.onChangeText('ab'))
    act(() => mockList.onEndReached())
    act(() => {
      jest.advanceTimersByTime(499)
    })
    results.push(snapshot())
    act(() => {
      jest.advanceTimersByTime(1)
    })
    results.push(snapshot())
    mockInput = {...mockInput, searchResults: []}
    screen.rerender(view())
    results.push({
      emptyText: screen.queryByText('No results found for "ab"') !== null,
      ...snapshot(),
    })
    mockTrace = []
    act(() => mockSearchInput!.onChangeText('abc'))
    act(() => mockSearchInput!.onClearText())
    results.push(snapshot())
    act(() => {
      jest.advanceTimersByTime(500)
    })
    results.push(snapshot())
    mockTrace = []
    act(() => mockSearchInput!.onSubmitEditing())
    act(() => {
      jest.advanceTimersByTime(500)
    })
    results.push(snapshot())
    mockTrace = []
    mockHasNext = false
    screen.rerender(view())
    act(() => mockList.onEndReached())
    results.push(snapshot())
    return results
  } finally {
    screen.unmount()
    jest.useRealTimers()
  }
}
it('preserves actual lodash debounce, clearing, typed query and native/web focus behavior', () => {
  for (const [native, mobile] of [
    [true, true],
    [false, true],
    [false, false],
  ] as const) {
    const r = interaction(FeedsScreen, native, mobile)
    expect(r[0]).toMatchObject({
      scrolls: [
        native
          ? ['index', {index: 3, animated: true}, true]
          : ['offset', {offset: mobile ? 104 : 121, animated: true}, true],
      ],
      compose: [{logContext: 'Fab'}],
    })
    expect(r[1]).toMatchObject({
      search: 'a',
      refresh: true,
      trace: ['refresh popular', 'reset'],
    })
    expect(r[2]).toMatchObject({search: 'ab', refresh: false, trace: []})
    expect(r[3]).toMatchObject({trace: ['search:ab']})
    expect(r[4]).toMatchObject({emptyText: true, refresh: false})
    expect(r[5]).toMatchObject({
      search: '',
      refresh: true,
      trace: ['refresh popular', 'reset'],
    })
    // The original trailing debounce remains pending even after clearing.
    expect(r[6]).toMatchObject({
      trace: ['refresh popular', 'reset', 'search:abc'],
    })
    expect(r[7]).toMatchObject({trace: ['search:']})
    expect(r[8]).toMatchObject({trace: []})
  }
})
async function refreshControl(
  Component: typeof FeedsScreen,
  synchronousFailure: boolean,
) {
  const {screen} = activeScreen(Component, true, true)
  const raw = {message: 'native raw'}
  let rejectSaved: ((reason: unknown) => void) | undefined
  let finishPopular: (() => void) | undefined
  mockSavedRefetch = () => {
    if (synchronousFailure) {
      // oxlint-disable-next-line typescript/only-throw-error -- check preserved native synchronous throw identity
      throw raw
    }
    return new Promise((_resolve, reject) => {
      rejectSaved = reject
    })
  }
  mockPopularRefetch = () =>
    new Promise(resolve => {
      finishPopular = () => resolve('popular')
    })
  let result: unknown,
    settled = false
  let pending: Promise<void> | undefined
  mockTrace = []
  act(() => {
    pending = mockList.onRefresh!().then(
      () => {
        settled = true
      },
      reason => {
        settled = true
        result = reason
      },
    )
  })
  const start = {refreshing: mockList.refreshing, trace: actionTrace(), settled}
  const turns: unknown[] = []
  if (!synchronousFailure) {
    await act(async () => {
      rejectSaved!(raw)
      for (let i = 0; i < 4; i++) {
        turns.push([settled, mockList.refreshing])
        await Promise.resolve()
      }
    })
    await act(async () => {
      finishPopular!()
      for (let i = 0; i < 6; i++) {
        turns.push([settled, mockList.refreshing])
        await Promise.resolve()
      }
      await pending
    })
  } else {
    await act(async () => {
      await pending
    })
  }
  const finish = {
    refreshing: mockList.refreshing,
    trace: actionTrace(),
    settled,
    resultIsRaw: result === raw,
  }
  screen.unmount()
  return {start, turns, finish}
}
it('preserves native Promise.all refresh scheduling, caught async rejection and raw synchronous failure', async () => {
  for (const synchronousFailure of [false, true]) {
    const r = await refreshControl(FeedsScreen, synchronousFailure)
    if (synchronousFailure) {
      expect(r.start).toEqual({
        refreshing: true,
        trace: ['refresh saved'],
        settled: false,
      })
      expect(r.finish).toEqual({
        refreshing: true,
        trace: ['refresh saved'],
        settled: true,
        resultIsRaw: true,
      })
    } else {
      expect(r.start).toEqual({
        refreshing: true,
        trace: ['refresh saved', 'refresh popular'],
        settled: false,
      })
      expect(r.turns).toEqual([
        ...Array(8).fill([false, true]),
        [true, true],
        [true, true],
      ])
      expect(r.finish).toEqual({
        refreshing: false,
        trace: ['refresh saved', 'refresh popular'],
        settled: true,
        resultIsRaw: false,
      })
    }
  }
})
