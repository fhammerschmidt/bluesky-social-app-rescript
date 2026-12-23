import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactNode,
  useContext as mockUseContext,
} from 'react'
import {
  Keyboard,
  Platform,
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  act,
  fireEvent,
  renderAsync,
  renderHook,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {SelectGifBtn} from '#/view/com/composer/photos/SelectGifBtn'
import {type DialogControlProps} from '#/components/Dialog'
import {useThrottledValue} from '#/components/hooks/useThrottledValue'
import {useGifPickerData} from './hooks/useGifPickerData'
import {useRecentGifs} from './hooks/useRecentGifs'
import {
  RQKEY_FEATURED,
  RQKEY_ROOT,
  RQKEY_SEARCH,
  useFeaturedGifsQuery,
  useGifSearchQuery,
} from './queries'
import {type Gif} from './types'
function gif(id: string): Gif {
  const media = {
    url: 'https://static.klipy.com/a.gif',
    dims: [100, 100] as [number, number],
    duration: 1,
    size: 100,
  }
  return {
    id,
    title: id,
    created: 1,
    hasaudio: false,
    media_formats: {preview: media, gif: media, tinygif: media},
    tags: [],
    content_description: '',
    itemurl: media.url,
    hascaption: false,
    flags: '',
    url: media.url,
  }
}
const first = gif('a')
const second = gif('b')
const body = {next: 'p2', results: [first, second]}
type QueryOptions = {
  queryKey: string[]
  queryFn: (input: {pageParam?: string}) => Promise<typeof body>
  initialPageParam: undefined
  getNextPageParam: (page: typeof body) => string
  enabled?: boolean
  gcTime?: number
}
const mockQuery = jest.fn((_options: QueryOptions) => {})
const mockSymbol = Symbol('query extra')
const mockFetchNext = jest.fn(() => Promise.resolve('next'))
const mockFeatured = {
  data: {pages: [body]},
  fetchNextPage: mockFetchNext,
  hasNextPage: true,
  [mockSymbol]: first,
  custom: 'featured',
}
const mockSearch = {
  data: {pages: [{next: '', results: [second]}]},
  fetchNextPage: mockFetchNext,
  hasNextPage: false,
  [mockSymbol]: second,
  custom: 'search',
}
Object.defineProperty(mockSearch, 'hidden', {value: 123, enumerable: false})
let mockLocales: Array<{regionCode?: string} | null> | undefined = [
  {regionCode: 'DE'},
]
let mockLocalesEnabled = true
let mockPlatform: 'ios' | 'android' | 'default' = 'ios'
const mockSession = createContext<{did: string} | null>(null)
let mockStored: unknown
const mockEvents: unknown[] = []
const mockAccount = {
  get(key: unknown) {
    mockEvents.push(['get', this === mockAccount, key])
    return mockStored
  },
  remove(key: unknown) {
    mockEvents.push(['remove', this === mockAccount, key])
    mockStored = undefined
  },
  set(key: unknown, value: unknown) {
    mockEvents.push(['set', this === mockAccount, key, value])
    mockStored = value
  },
}
const mockMetric = jest.fn((name: string, props: unknown) => {
  mockEvents.push(['metric', name, props])
})
const mockOpen = jest.fn(() => {
  mockEvents.push(['open'])
})
const mockControl: DialogControlProps = {
  id: 'gif',
  ref: {current: null},
  open: mockOpen,
  close: jest.fn(),
}
const mockOnClose = jest.fn()
const mockOnSelect = jest.fn((_gif: Gif) => {})
const mockDialog = jest.fn(
  (
    _props: Parameters<typeof SelectGifBtn>[0] & {control: DialogControlProps},
  ) => {},
)
const mockIcon = jest.fn((_props: {style?: unknown; size: string}) => {})
const mockTheme = {atoms: {text_contrast_low: {color: '#aaa'}}}
jest.mock('@tanstack/react-query', () => ({
  useInfiniteQuery: (options: QueryOptions) => {
    mockQuery(options)
    return options.queryKey[1] === 'featured' ? mockFeatured : mockSearch
  },
}))
jest.mock('expo-localization', () => ({
  get getLocales() {
    return mockLocalesEnabled ? () => mockLocales : undefined
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockUseContext(mockSession)}),
}))
jest.mock('#/storage', () => ({
  get account() {
    return mockAccount
  },
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (name: string, props: unknown) => mockMetric(name, props),
  }),
}))
jest.mock('#/alf', () => ({atoms: {}, useTheme: () => mockTheme}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    disabled,
    testID,
    children,
  }: PropsWithChildren<{
    label: string
    onPress: () => void
    disabled?: boolean
    testID: string
  }>) =>
    mockCreateElement(
      MockPressable,
      {accessibilityLabel: label, onPress, disabled, testID},
      children,
    ),
}))
jest.mock('#/components/icons/SvgIconGif', () => ({
  GifSquare_Stroke2_Corner2_Rounded: (
    props: Parameters<typeof mockIcon>[0],
  ) => {
    mockIcon(props)
    return mockCreateElement(MockText, null, 'gif icon')
  },
}))
jest.mock('#/features/gifPicker/GifPickerDialog', () => ({
  GifPickerDialog: (props: Parameters<typeof mockDialog>[0]) => {
    mockDialog(props)
    return null
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(child: ReactNode) {
  return (
    <I18nProvider i18n={i18n}>
      <MockView>{child}</MockView>
    </I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockStored = undefined
  mockLocales = [{regionCode: 'DE'}]
  mockLocalesEnabled = true
  mockPlatform = 'ios'
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})
afterEach(() => {
  jest.restoreAllMocks()
  jest.useRealTimers()
})

test('native query keys, flags, request parameter ordering, locale optional chain and raw errors', async () => {
  jest.spyOn(Platform, 'select').mockImplementation(spec => {
    const keys: {ios?: unknown; android?: unknown; default?: unknown} = spec
    return keys[mockPlatform] ?? keys.default
  })
  const response = new Response('{}', {status: 200})
  const json = jest.spyOn(response, 'json').mockResolvedValue(body)
  const fetchSpy = jest.spyOn(globalThis, 'fetch').mockResolvedValue(response)
  renderHook(() => useFeaturedGifsQuery())
  let options = mockQuery.mock.lastCall?.[0]
  expect(RQKEY_ROOT).toBe('klipy-gif-service')
  expect(RQKEY_FEATURED).toEqual(['klipy-gif-service', 'featured'])
  expect(RQKEY_SEARCH('cat')).toEqual(['klipy-gif-service', 'search', 'cat'])
  expect(options).toMatchObject({
    queryKey: RQKEY_FEATURED,
    enabled: undefined,
    gcTime: 0,
    initialPageParam: undefined,
  })
  expect(options?.getNextPageParam(body)).toBe('p2')
  const result = await options?.queryFn({})
  expect(result).toEqual({next: body.next, results: body.results})
  expect(result?.results).toBe(body.results)
  expect(fetchSpy).toHaveBeenLastCalledWith(
    'https://gifs.bsky.app/klipy/v2/featured?client_key=bluesky-ios&limit=30&contentfilter=low&locale=de',
    {method: 'GET', headers: {'Content-Type': 'application/json'}},
  )
  mockPlatform = 'android'
  mockLocales = [null]
  renderHook(() => useGifSearchQuery('a b&c', {enabled: true}))
  options = mockQuery.mock.lastCall?.[0]
  expect(options).toMatchObject({
    queryKey: RQKEY_SEARCH('a b&c'),
    enabled: true,
    initialPageParam: undefined,
  })
  await options?.queryFn({pageParam: 'x/y'})
  expect(fetchSpy).toHaveBeenLastCalledWith(
    'https://gifs.bsky.app/klipy/v2/search?client_key=bluesky-android&limit=30&contentfilter=low&q=a+b%26c&pos=x%2Fy',
    {method: 'GET', headers: {'Content-Type': 'application/json'}},
  )
  mockPlatform = 'default'
  mockLocalesEnabled = false
  await options?.queryFn({pageParam: ''})
  expect(fetchSpy).toHaveBeenLastCalledWith(
    'https://gifs.bsky.app/klipy/v2/search?client_key=bluesky-web&limit=30&contentfilter=low&q=a+b%26c&pos=',
    {method: 'GET', headers: {'Content-Type': 'application/json'}},
  )
  renderHook(() => useGifSearchQuery('', {enabled: true}))
  expect(mockQuery.mock.lastCall?.[0].enabled).toBe(false)
  renderHook(() => useGifSearchQuery('cat', {enabled: false}))
  expect(mockQuery.mock.lastCall?.[0].enabled).toBe(false)
  renderHook(() => useGifSearchQuery('cat'))
  expect(mockQuery.mock.lastCall?.[0].enabled).toBe(true)
  renderHook(() => useFeaturedGifsQuery({enabled: false}))
  expect(mockQuery.mock.lastCall?.[0].enabled).toBe(false)
  if (!options) throw new Error('test query options')
  const rejected = new Error('transport')
  fetchSpy.mockRejectedValueOnce(rejected)
  await expect(options.queryFn({})).rejects.toBe(rejected)
  const jsonError = new SyntaxError('invalid JSON')
  json.mockRejectedValueOnce(jsonError)
  await expect(options.queryFn({})).rejects.toBe(jsonError)
  fetchSpy.mockResolvedValueOnce(new Response('{}', {status: 503}))
  await expect(options.queryFn({})).rejects.toThrow(
    'Failed to fetch KLIPY API (status 503)',
  )
})

test('GIF data hook runs both queries, preserves open result fields and symbol identity', () => {
  const {result, rerender} = renderHook(
    ({query, enabled}: {query: string; enabled?: boolean}) =>
      useGifPickerData(query, {enabled}),
    {initialProps: {query: ''}},
  )
  expect(
    mockQuery.mock.calls.slice(-2).map(([p]) => [p.queryKey, p.enabled]),
  ).toEqual([
    [RQKEY_FEATURED, true],
    [RQKEY_SEARCH(''), false],
  ])
  expect(result.current.isSearching).toBe(false)
  expect(result.current.data).toBe(mockFeatured.data)
  expect(result.current).not.toBe(mockFeatured)
  expect(Object.getOwnPropertySymbols(result.current)).toContain(mockSymbol)
  expect(Reflect.get(result.current, mockSymbol)).toBe(first)
  rerender({query: 'cat', enabled: true})
  expect(
    mockQuery.mock.calls.slice(-2).map(([p]) => [p.queryKey, p.enabled]),
  ).toEqual([
    [RQKEY_FEATURED, false],
    [RQKEY_SEARCH('cat'), true],
  ])
  expect(result.current.isSearching).toBe(true)
  expect(result.current.data).toBe(mockSearch.data)
  expect(Reflect.get(result.current, mockSymbol)).toBe(second)
  expect(Reflect.get(result.current, 'custom')).toBe('search')
  expect(Object.hasOwn(result.current, 'hidden')).toBe(false)
  expect(result.current.fetchNextPage).toBe(mockFetchNext)
  rerender({query: 'cat', enabled: false})
  expect(mockQuery.mock.calls.slice(-2).map(([p]) => p.enabled)).toEqual([
    false,
    false,
  ])
})

test('recents preserve raw array and GIF references, clear legacy invalid storage and cap at twenty', () => {
  const account = {did: 'did:plc:viewer'}
  const wrapper = ({children}: PropsWithChildren) => (
    <mockSession.Provider value={account}>{children}</mockSession.Provider>
  )
  mockStored = [first, second]
  const {result} = renderHook(() => useRecentGifs(), {wrapper})
  expect(result.current.hasRecents).toBe(true)
  expect(result.current.getRecents()).toBe(mockStored)
  expect(mockEvents.at(-1)).toEqual(['get', true, [account.did, 'recentGifs']])
  result.current.addRecent(second)
  expect(mockStored).toEqual([second, first])
  expect((mockStored as Gif[])[0]).toBe(second)
  expect(mockEvents.at(-1)).toEqual([
    'set',
    true,
    [account.did, 'recentGifs'],
    [second, first],
  ])
  mockStored = [first, 'legacy serialized GIF']
  expect(result.current.getRecents()).toEqual([])
  expect(mockEvents.at(-1)).toEqual([
    'remove',
    true,
    [account.did, 'recentGifs'],
  ])
  mockStored = [null]
  const cleared = renderHook(() => useRecentGifs(), {wrapper})
  expect(cleared.result.current.hasRecents).toBe(false)
  expect(mockEvents.at(-1)).toEqual([
    'remove',
    true,
    [account.did, 'recentGifs'],
  ])
  mockStored = Array.from({length: 25}, (_, i) => gif(`${i}`))
  result.current.addRecent(first)
  expect((mockStored as Gif[]).length).toBe(20)
  expect((mockStored as Gif[])[0]).toBe(first)
  const absent = renderHook(() => useRecentGifs())
  const count = mockEvents.length
  expect(absent.result.current.hasRecents).toBe(false)
  expect(absent.result.current.getRecents()).toEqual([])
  absent.result.current.addRecent(second)
  expect(mockEvents).toHaveLength(count)
})

test('generic throttle keeps object identity and timer cleanup; composer button keeps metric/keyboard/open order', async () => {
  jest.useFakeTimers()
  const value1 = {id: 1},
    value2 = {id: 2},
    value3 = {id: 3}
  const {result, rerender, unmount} = renderHook(
    ({value}: {value: {id: number}}) => useThrottledValue(value, 100),
    {initialProps: {value: value1}},
  )
  expect(result.current).toBe(value1)
  rerender({value: value2})
  act(() => jest.advanceTimersByTime(40))
  rerender({value: value3})
  expect(result.current).toBe(value1)
  act(() => jest.advanceTimersByTime(60))
  expect(result.current).toBe(value3)
  const timers = jest.getTimerCount()
  unmount()
  expect(jest.getTimerCount()).toBeLessThan(timers)
  jest.useRealTimers()
  jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    mockEvents.push(['keyboard'])
  })
  const button = await renderAsync(
    wrap(<SelectGifBtn onClose={mockOnClose} onSelectGif={mockOnSelect} />),
  )
  expect(mockDialog.mock.lastCall?.[0]).toMatchObject({
    control: mockControl,
    onClose: mockOnClose,
    onSelectGif: mockOnSelect,
  })
  fireEvent.press(button.getByTestId('openGifBtn'))
  expect(mockEvents.slice(-3)).toEqual([
    ['metric', 'composer:gif:open', {}],
    ['keyboard'],
    ['open'],
  ])
  await button.rerenderAsync(
    wrap(<SelectGifBtn onSelectGif={mockOnSelect} disabled />),
  )
  expect(mockIcon.mock.lastCall?.[0]).toMatchObject({
    size: 'lg',
    style: mockTheme.atoms.text_contrast_low,
  })
  const count = mockEvents.length
  fireEvent.press(button.getByTestId('openGifBtn'))
  expect(mockEvents).toHaveLength(count)
})
