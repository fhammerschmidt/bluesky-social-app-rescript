import {
  createContext as mockCreateContext,
  createRef,
  type ReactElement,
  useContext as mockUseContext,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ProfileFeedgens} from '../feeds/ProfileFeedgens'
import {ProfileLists} from './ProfileLists'

type Props = Parameters<typeof ProfileLists>[0]
type View = {uri: string; _reactKey?: string; extra: symbol}
type Item = View | {_reactKey: string}
type ListProps = {
  data: Item[]
  keyExtractor: (item: Item) => string
  renderItem: (p: {
    item: Item
    index: number
  }) => ReactElement<{style?: unknown}> | null
  ListFooterComponent: () => ReactElement | null
  refreshing: boolean
  onRefresh: () => Promise<void>
  onEndReached: () => Promise<void>
  testID?: string
  ref?: unknown
  headerOffset: number
  progressViewOffset?: number
  removeClippedSubviews: boolean
  desktopFixedHeight: boolean
  contentContainerStyle: {minHeight: number}
}
type FooterProps = {
  hasNextPage: boolean
  isFetchingNextPage: boolean
  onRetry: () => Promise<unknown>
  error: string
  height: number
}
type ButtonProps = {
  label: string
  text: string
  onPress: () => void
  size: string
  color: string
}
type EmptyProps = {
  message: string
  button?: ButtonProps
  style?: unknown
  textStyle: unknown
}
const mockA: View = {uri: 'at://a', _reactKey: 'custom-a', extra: Symbol('a')}
const mockB: View = {uri: 'at://b', extra: Symbol('b')}
const mockData = {
  pages: [
    {lists: [mockA], feeds: [mockA]},
    {lists: [mockB], feeds: [mockB]},
  ],
}
const mockTrace: unknown[][] = []
const mockRefetch = jest.fn((): Promise<unknown> => Promise.resolve())
const mockFetch = jest.fn((): Promise<unknown> => Promise.resolve())
const mockInvalidate = jest.fn((options: unknown) => {
  mockTrace.push(['invalidate', options])
  return Promise.resolve()
})
const mockQueryClient = {invalidateQueries: mockInvalidate}
const mockNavigate = jest.fn((...args: unknown[]) =>
  mockTrace.push(['navigate', ...args]),
)
const mockNavigation = {navigate: mockNavigate}
const mockScroll = jest.fn((v: unknown) => mockTrace.push(['scroll', v]))
const mockNativeRef = {scrollToOffset: mockScroll}
const mockTag = jest.fn((_tag: number | null) => {})
const mockFindTag = jest.fn((_ref: unknown) => 42)
const mockList = jest.fn((_p: ListProps) => {})
const mockFooter = jest.fn((_p: FooterProps) => {})
const mockEmpty = jest.fn((_p: EmptyProps) => {})
const mockCard = jest.fn((_p: {view: unknown; kind: string}) => {})
const mockError = jest.fn(
  (_p: {message: string; onPressTryAgain: () => Promise<unknown>}) => {},
)
const mockRetry = jest.fn((_p: {label: string; onPress: () => void}) => {})
const mockLog = jest.fn((...args: unknown[]) =>
  mockTrace.push(['log', ...args]),
)
const mockQueryCall = jest.fn(
  (_kind: string, _did: string, _opts: unknown) => {},
)
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: 'medium'},
    border_contrast_low: {borderColor: 'low'},
  },
}
const mockAccount = {did: 'did:plc:a'}
const mockDefaults = {
  data: mockData as typeof mockData | undefined,
  isPending: false,
  isFetchingNextPage: false,
  hasNextPage: true,
  isError: false,
  error: null as unknown,
  refetch: mockRefetch,
  fetchNextPage: mockFetch,
}
const mockContext = mockCreateContext<{
  query: typeof mockDefaults
  preferences: object | null
  account: typeof mockAccount | null
  native: boolean
}>({
  query: mockDefaults,
  preferences: {},
  account: mockAccount,
  native: true,
})
let mockNative = true
const mockPrefs = {}
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_WEB() {
    return !mockNative
  },
}))
jest.mock('react-native', () => {
  const actual = jest.requireActual<object>('react-native')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(actual),
      useWindowDimensions: {
        enumerable: true,
        value: () => ({height: 600, width: 300}),
      },
    },
  )
})
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  ios: (value: unknown) => (mockNative ? value : undefined),
}))
jest.mock('#/state/queries/profileListsQueries', () => ({
  RQKEY: (did: string) => ['profile-lists', did],
  useProfileListsQuery: (did: string, opts: unknown) => {
    mockQueryCall('lists', did, opts)
    return mockUseContext(mockContext).query
  },
}))
jest.mock('#/state/queries/profileFeedgensQueries', () => ({
  RQKEY: (did: string) => ['profile-feedgens', did],
  useProfileFeedgensQuery: (did: string, opts: unknown) => {
    mockQueryCall('feeds', did, opts)
    return mockUseContext(mockContext).query
  },
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockUseContext(mockContext).preferences}),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockUseContext(mockContext).account}),
}))
jest.mock('@tanstack/react-query', () => ({
  useQueryClient: () => mockQueryClient,
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/view/com/util/listNativeTag', () => ({
  findListNativeTag: (ref: unknown) => mockFindTag(ref),
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (e: unknown) => (e ? 'cleaned' : ''),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('#/view/com/util/List', () => ({
  List: (p: ListProps) => {
    'use no memo'
    mockList(p)
    return (
      <MockView>
        {p.data.map((item, index) => (
          <MockView key={p.keyExtractor(item)}>
            {p.renderItem({item, index})}
          </MockView>
        ))}
        {p.ListFooterComponent()}
      </MockView>
    )
  },
}))
jest.mock('#/components/Lists', () => {
  const component = (p: FooterProps) => {
    'use no memo'
    mockFooter(p)
    return <MockText>footer</MockText>
  }
  return {ListFooter: component, Footer$make: component}
})
jest.mock('#/view/com/util/EmptyState', () => {
  const mockComponentAlias = (p: EmptyProps) => {
    'use no memo'
    mockEmpty(p)
    return <MockText>{p.message}</MockText>
  }
  return {EmptyState: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: (p: Parameters<typeof mockError>[0]) => {
    mockError(p)
    return <MockText>{p.message}</MockText>
  },
}))
jest.mock('#/view/com/util/LoadMoreRetryBtn', () => ({
  LoadMoreRetryBtn: (p: Parameters<typeof mockRetry>[0]) => {
    mockRetry(p)
    return <MockText>{p.label}</MockText>
  },
}))
jest.mock('#/components/FeedCardSkeleton', () => ({
  FeedCardListSkeleton: () => <MockText>skeleton</MockText>,
}))
jest.mock('#/components/ListCard', () => ({
  Default: (p: {view: unknown}) => {
    mockCard({...p, kind: 'list'})
    return <MockText>list card</MockText>
  },
}))
jest.mock('#/components/FeedCard', () => ({
  Default: (p: {view: unknown}) => {
    mockCard({...p, kind: 'feed'})
    return <MockText>feed card</MockText>
  },
}))
jest.mock('#/components/icons/SvgIconBulletList', () => ({
  BulletList_Stroke1_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconHashtag', () => ({
  HashtagWide_Stroke1_Corner0_Rounded: () => null,
}))

const rows = [
  {
    name: 'lists',
    Component: ProfileLists,
    kind: 'list',
    queryKey: 'profile-lists',
    emptySelf: "You haven't created any lists yet.",
    emptyOther: 'No lists',
    button: 'Create a list',
    color: 'primary',
    route: 'Lists',
  },
  {
    name: 'feeds',
    Component: ProfileFeedgens,
    kind: 'feed',
    queryKey: 'profile-feedgens',
    emptySelf: "You haven't made any custom feeds yet.",
    emptyOther: 'No custom feeds yet',
    button: 'Browse custom feeds',
    color: 'secondary',
    route: 'Feeds',
  },
]
const lastList = () => mockList.mock.lastCall![0]
const makeProps = () => {
  const ref = createRef<{scrollToTop: () => void}>()
  const scrollElRef = {
    current: mockNativeRef,
  } as unknown as Props['scrollElRef']
  return {
    ref,
    did: mockAccount.did,
    scrollElRef,
    headerOffset: 12.5,
    enabled: true,
    testID: 'profile-cards',
    setScrollViewTag: mockTag,
  }
}
const ctx = (
  query = mockDefaults,
  preferences: object | null = mockPrefs,
  account: typeof mockAccount | null = mockAccount,
) => ({query, preferences, account, native: mockNative})

beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockNative = true
  mockRefetch.mockResolvedValue(undefined)
  mockFetch.mockResolvedValue(undefined)
  i18n.load({en, de})
  i18n.activate('en')
})

describe.each(rows)(
  '$name profile section',
  ({
    name,
    Component,
    kind,
    queryKey,
    emptySelf,
    emptyOther,
    button,
    color,
    route,
  }) => {
    const element = (props: Props, context = ctx()) => (
      <I18nProvider i18n={i18n}>
        <mockContext.Provider value={context}>
          <Component {...props} />
        </mockContext.Provider>
      </I18nProvider>
    )
    test('preserves actual raw records, native offsets, imperative ref, preferences and footer', async () => {
      const props = makeProps()
      const rendered = await renderAsync(element(props))
      const p = lastList()
      expect(mockQueryCall).toHaveBeenLastCalledWith(name, mockAccount.did, {
        enabled: true,
      })
      expect(p.data.map(p.keyExtractor)).toEqual(['custom-a', 'at://b'])
      expect(p.data[0]).toBe(mockA)
      expect(p.data[1]).toBe(mockB)
      expect(p.ref === props.scrollElRef).toBe(true)
      expect(p.testID).toBe('profile-cards-flatlist')
      expect(p.headerOffset).toBe(12.5)
      expect(p.progressViewOffset).toBe(0)
      expect(p.contentContainerStyle).toEqual({minHeight: 612.5})
      expect(p.removeClippedSubviews).toBe(true)
      expect(p.desktopFixedHeight).toBe(true)
      expect(mockCard.mock.calls.map(([p]) => p.kind)).toEqual([kind, kind])
      expect(mockCard.mock.calls[0]?.[0].view).toBe(mockA)
      expect(mockFindTag.mock.lastCall?.[0]).toBe(mockNativeRef)
      expect(mockTag).toHaveBeenLastCalledWith(42)
      expect(mockFooter).toHaveBeenLastCalledWith({
        hasNextPage: true,
        isFetchingNextPage: false,
        onRetry: mockFetch,
        error: '',
        height: 192.5,
      })
      expect(p.renderItem({item: mockA, index: 0})?.props.style).toEqual([
        false,
        {borderColor: 'low'},
        {px_lg: true},
        {py_lg: true},
      ])
      props.ref.current?.scrollToTop()
      expect(mockTrace).toEqual([
        ['scroll', {animated: true, offset: -12.5}],
        ['invalidate', {queryKey: [queryKey, mockAccount.did]}],
      ])
      await rendered.rerenderAsync(element(props, ctx(mockDefaults, null)))
      expect(lastList().data[0]).toBe(mockA)
      expect(lastList().renderItem({item: mockA, index: 0})).toBeNull()
      await rendered.unmountAsync()
    })
    test('web first row retains border, no native tag; disabled query keeps undefined vs false', async () => {
      mockNative = false
      const props = makeProps()
      const rendered = await renderAsync(
        element({...props, enabled: undefined}),
      )
      expect(mockQueryCall).toHaveBeenLastCalledWith(name, mockAccount.did, {
        enabled: undefined,
      })
      expect(lastList().progressViewOffset).toBeUndefined()
      expect(mockTag).not.toHaveBeenCalled()
      expect(
        lastList().renderItem({item: mockA, index: 0})?.props.style,
      ).toEqual([
        {border_t: true},
        {borderColor: 'low'},
        {px_lg: true},
        {py_lg: true},
      ])
      props.ref.current?.scrollToTop()
      expect(mockTrace[0]).toEqual(['scroll', {animated: false, offset: -12.5}])
      await rendered.rerenderAsync(element({...props, enabled: false}))
      expect(mockQueryCall).toHaveBeenLastCalledWith(name, mockAccount.did, {
        enabled: false,
      })
      expect(mockTag).not.toHaveBeenCalled()
      await rendered.unmountAsync()
    })
    test('pending, empty/error sentinels, self button vs other, no load-error row on existing data', async () => {
      const props = makeProps()
      const rendered = await renderAsync(
        element(
          props,
          ctx({...mockDefaults, data: undefined, isPending: true}),
        ),
      )
      expect(lastList().data).toEqual([{_reactKey: '__loading__'}])
      expect(rendered.getByText('skeleton')).toBeTruthy()
      const emptyQuery = {
        ...mockDefaults,
        data: {pages: []},
        isError: true,
        error: new Error('bad'),
      }
      await rendered.rerenderAsync(element(props, ctx(emptyQuery)))
      const [err, empty] = lastList().data
      expect(lastList().data.map(lastList().keyExtractor)).toEqual([
        '__error__',
        '__empty__',
      ])
      expect(lastList().ListFooterComponent()).toBeNull()
      expect(mockError.mock.lastCall?.[0].onPressTryAgain).toBe(mockRefetch)
      expect(rendered.getByText(emptySelf)).toBeTruthy()
      expect(mockEmpty.mock.lastCall?.[0].button).toMatchObject({
        label: button,
        text: button,
        size: 'small',
        color,
      })
      mockEmpty.mock.lastCall?.[0].button?.onPress()
      expect(mockNavigate).toHaveBeenLastCalledWith(route)
      await rendered.rerenderAsync(
        element(props, ctx(emptyQuery, mockPrefs, {did: 'did:plc:other'})),
      )
      expect(lastList().data[0]).toBe(err)
      expect(lastList().data[1]).toBe(empty)
      expect(mockEmpty.mock.lastCall?.[0].button).toBeUndefined()
      expect(rendered.getByText(emptyOther)).toBeTruthy()
      await rendered.rerenderAsync(
        element(
          props,
          ctx({...mockDefaults, isError: true, error: new Error('bad')}),
        ),
      )
      expect(lastList().data).toEqual(
        mockData.pages.flatMap(page => page.lists),
      )
      expect(mockRetry).not.toHaveBeenCalled()
      expect(mockFooter.mock.lastCall?.[0]).toMatchObject({
        error: 'cleaned',
        height: 192.5,
      })
      await rendered.unmountAsync()
    })
    test('native refresh/drop raw errors and pagination gating retain original semantics', async () => {
      const props = makeProps()
      const raw = {reason: Symbol('raw error')}
      let reject!: (v: unknown) => void
      mockRefetch.mockImplementationOnce(
        () =>
          new Promise((_resolve, r) => {
            reject = r
          }),
      )
      const rendered = await renderAsync(element(props))
      let pending: Promise<void> | undefined
      await act(async () => {
        pending = lastList().onRefresh()
        await Promise.resolve()
      })
      expect(lastList().refreshing).toBe(true)
      await act(async () => {
        reject(raw)
        await pending
      })
      expect(lastList().refreshing).toBe(false)
      expect(mockLog.mock.lastCall?.[0]).toBe('Failed to refresh ' + name)
      expect((mockLog.mock.lastCall?.[1] as {message: unknown}).message).toBe(
        raw,
      )
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Preserve original raw JS rejection identity.
      mockFetch.mockRejectedValueOnce(raw)
      await act(async () => {
        await lastList().onEndReached()
      })
      expect(mockLog.mock.lastCall?.[0]).toBe('Failed to load more ' + name)
      expect((mockLog.mock.lastCall?.[1] as {message: unknown}).message).toBe(
        raw,
      )
      for (const skip of [
        {isFetchingNextPage: true},
        {hasNextPage: false},
        {isError: true},
      ]) {
        await rendered.rerenderAsync(
          element(props, ctx({...mockDefaults, ...skip})),
        )
        await lastList().onEndReached()
      }
      expect(mockFetch).toHaveBeenCalledTimes(1)
      await rendered.unmountAsync()
    })
  },
)
