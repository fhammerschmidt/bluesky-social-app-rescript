import {type PropsWithChildren} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  fireEvent,
  renderAsync,
  renderHookAsync,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {FILTER_PARAM_KEYS, type SearchFilters} from '../searchParams'
import {
  getTabIndex,
  scrollToTopWeb,
  useQueryManager,
  withoutSearchParams,
} from '../searchQueryManager'
import {SearchScreenInner} from '../SearchScreenInner'

let mockWeb = true
let mockHasSession = true
let mockGtTablet = true
const mockReplace = jest.fn()
const mockSetParams = jest.fn()
const mockNavigation = {replace: mockReplace, setParams: mockSetParams}
let mockRoute: {name: string; params?: Record<string, unknown>} = {
  name: 'Search',
  params: {
    q: 'cats',
    tab: 'latest',
    lang: 'de',
    author: 'alice.test',
    unrelated: 42,
  },
}
const mockScrollTo = jest.fn()
const mockResults = jest.fn((_props: Record<string, unknown>) => {})
const mockExplore = jest.fn((_props: Record<string, unknown>) => {})

jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
  useRoute: () => mockRoute,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockHasSession}),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({mockAtom: String(key)})}),
  useTheme: () => ({
    atoms: {border_contrast_low: {}, text_contrast_medium: {}},
  }),
  useBreakpoints: () => ({gtTablet: mockGtTablet}),
}))
jest.mock('#/components/Layout', () => ({
  Center: ({children}: PropsWithChildren) => children,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/lib/LegacyIcons', () => {
  const Component = () => null
  return {MagnifyingGlassIcon: Component, MagnifyingGlass$make: Component}
})
jest.mock('../SearchResults', () => {
  const SearchResults = (
    props: Record<string, unknown> & {onPageSelected: (index: number) => void},
  ) => {
    'use no memo'
    mockResults(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel="select tab"
        accessibilityHint=""
        onPress={() => props.onPageSelected(2)}>
        <MockText>results</MockText>
      </MockPressable>
    )
  }
  return {SearchResults, make: SearchResults}
})
jest.mock('../Explore', () => {
  const Explore = (props: Record<string, unknown>) => {
    'use no memo'
    mockExplore(props)
    return <MockText>explore</MockText>
  }
  return {Explore, make: Explore}
})

const originalWindow = Object.getOwnPropertyDescriptor(globalThis, 'window')
beforeEach(() => {
  jest.clearAllMocks()
  mockWeb = true
  mockHasSession = true
  mockGtTablet = true
  mockRoute = {
    name: 'Search',
    params: {
      q: 'cats',
      tab: 'latest',
      lang: 'de',
      author: 'alice.test',
      unrelated: 42,
    },
  }
  Object.defineProperty(globalThis, 'window', {
    configurable: true,
    value: {scrollTo: mockScrollTo},
  })
})
afterEach(() => {
  if (originalWindow)
    Object.defineProperty(globalThis, 'window', originalWindow)
  else Reflect.deleteProperty(globalThis, 'window')
})
function provider(locale: 'en' | 'de') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return ({children}: PropsWithChildren) => (
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  )
}

describe('search query manager', () => {
  it('maps route tabs, removes only search keys and preserves enumerable extras', () => {
    expect([
      getTabIndex(),
      getTabIndex('feed'),
      getTabIndex('user'),
      getTabIndex('profile'),
      getTabIndex('latest'),
    ]).toEqual([0, 3, 2, 2, 1])
    const symbol = Symbol('extra')
    const params = {
      q: 'cats',
      tab: 'latest',
      ...Object.fromEntries(FILTER_PARAM_KEYS.map(key => [key, 'x'])),
      unrelated: 42,
      [symbol]: 'symbol',
    }
    const remaining = withoutSearchParams(params)
    expect(remaining).toEqual({unrelated: 42, [symbol]: 'symbol'})
    expect(params.q).toBe('cats')
    expect(withoutSearchParams(undefined)).toEqual({})
    scrollToTopWeb()
    expect(mockScrollTo).toHaveBeenLastCalledWith(0, 0)
    mockWeb = false
    scrollToTopWeb()
    expect(mockScrollTo).toHaveBeenCalledTimes(1)
  })
  it('web preserves raw from:me, fixed params, unrelated route values and memo identity', async () => {
    const fixedParams = {author: 'fixed.test'} satisfies SearchFilters
    const hook = await renderHookAsync(useQueryManager, {
      initialProps: {initialQuery: 'cats from:me', fixedParams},
    })
    const initial = hook.result.current
    expect(initial.query).toBe('cats from:me')
    expect(initial.fromMe).toBe(true)
    expect(initial.filters).toEqual({author: 'fixed.test', lang: 'de'})
    expect(initial.hasFilters).toBe(true)
    await hook.rerenderAsync({initialQuery: 'cats from:me', fixedParams})
    expect(hook.result.current).toBe(initial)
    initial.setFilters({author: 'other.test', media: 'true'})
    expect(mockReplace).toHaveBeenCalledWith('Search', {
      q: 'cats',
      tab: 'latest',
      unrelated: 42,
      author: 'fixed.test',
      media: 'true',
    })
    expect(mockSetParams).not.toHaveBeenCalled()
    mockRoute = {
      name: 'ProfileSearch',
      params: {q: 'new', author: 'ignored', lang: 'en'},
    }
    await hook.rerenderAsync({initialQuery: 'new', fixedParams})
    expect(hook.result.current.fromMe).toBe(false)
    expect(hook.result.current.filters).toEqual({
      author: 'fixed.test',
      lang: 'en',
    })
    expect(hook.result.current.setFilters).not.toBe(initial.setFilters)
    hook.result.current.setFilters({})
    expect(mockReplace).toHaveBeenLastCalledWith('ProfileSearch', {
      q: 'new',
      author: 'fixed.test',
    })
  })
  it('native sets all filter keys, including undefined for removed filters', async () => {
    mockWeb = false
    const hook = await renderHookAsync(useQueryManager, {
      initialProps: {initialQuery: 'cats'},
    })
    expect(hook.result.current.filters).toEqual({
      author: 'alice.test',
      lang: 'de',
    })
    hook.result.current.setFilters({media: 'true'})
    const expected = Object.fromEntries(
      FILTER_PARAM_KEYS.map(key => [key, key === 'media' ? 'true' : undefined]),
    )
    expect(mockSetParams).toHaveBeenCalledWith(expected)
    expect(mockReplace).not.toHaveBeenCalled()
    mockRoute = {name: 'Search', params: undefined}
    await hook.rerenderAsync({initialQuery: ''})
    expect(hook.result.current.filters).toEqual({})
    expect(hook.result.current.hasFilters).toBe(false)
  })
  it('switches results, explore and logged-out branches without changing callbacks or header props', async () => {
    const setActiveTab = jest.fn(),
      focusSearchInput = jest.fn()
    const screen = await renderAsync(
      <SearchScreenInner
        activeTab={1}
        setActiveTab={setActiveTab}
        query="cats"
        filters={{}}
        hasFilters={false}
        fromMe={false}
        headerHeight={70}
        focusSearchInput={focusSearchInput}
      />,
      {wrapper: provider('en')},
    )
    expect(mockResults.mock.lastCall![0]).toMatchObject({
      query: 'cats',
      filters: {},
      hasFilters: false,
      fromMe: false,
      activeTab: 1,
      headerHeight: 70,
    })
    fireEvent.press(screen.getByRole('button', {name: 'select tab'}))
    expect(setActiveTab).toHaveBeenCalledWith(2)
    await screen.rerenderAsync(
      <SearchScreenInner
        activeTab={0}
        setActiveTab={setActiveTab}
        query=""
        filters={{lang: 'en'}}
        hasFilters
        fromMe
        headerHeight={80}
        focusSearchInput={focusSearchInput}
      />,
    )
    expect(mockResults.mock.lastCall![0]).toMatchObject({
      query: '',
      filters: {lang: 'en'},
      hasFilters: true,
      fromMe: true,
      headerHeight: 80,
    })
    await screen.rerenderAsync(
      <SearchScreenInner
        activeTab={0}
        setActiveTab={setActiveTab}
        query=""
        filters={{}}
        hasFilters={false}
        fromMe={false}
        headerHeight={90}
        focusSearchInput={focusSearchInput}
      />,
    )
    expect(mockExplore.mock.lastCall![0]).toMatchObject({
      focusSearchInput,
      headerHeight: 90,
    })
    mockHasSession = false
    await screen.rerenderAsync(
      <SearchScreenInner
        activeTab={1}
        setActiveTab={setActiveTab}
        query=""
        filters={{}}
        hasFilters={false}
        fromMe={false}
        headerHeight={90}
        focusSearchInput={focusSearchInput}
      />,
    )
    expect(
      screen.getByText('Find posts, users, and feeds on Bluesky'),
    ).toBeTruthy()
    expect(screen.getByText('Search')).toBeTruthy()
    mockGtTablet = false
    await screen.rerenderAsync(
      <SearchScreenInner
        activeTab={2}
        setActiveTab={setActiveTab}
        query=""
        filters={{}}
        hasFilters={false}
        fromMe={false}
        headerHeight={90}
        focusSearchInput={focusSearchInput}
      />,
    )
    expect(screen.queryByText('Search')).toBeNull()
  })
})
