import {
  type ComponentProps,
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactElement,
} from 'react'
import {View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {FeedPage as V2} from '#/features/followingV2/home/FollowingV2FeedPage'
import {FeedPage as Legacy} from './FeedPage'

type Props = ComponentProps<typeof Legacy>
type NativeList = typeof mockList
type FeedRef = typeof mockRefreshRef
type PostProps = {
  testID?: string
  enabled: boolean
  isActive?: boolean
  feed: string
  feedParams?: unknown
  pollInterval: number
  disablePoll: boolean
  scrollElRef: React.Ref<NativeList>
  ref?: React.Ref<FeedRef>
  onScrolledDownChange: (value: boolean) => void
  onHasNew: (value: boolean) => void
  renderEmptyState: () => ReactElement
  renderEndOfFeed?: () => ReactElement
  headerOffset: number
  savedFeedConfig?: unknown
  isVideoFeed: boolean
}
type NodeState = {index?: number; routes: {name: string; state?: NodeState}[]}
const mockTrace: unknown[][] = []
let mockNative = true
let mockE2E = false
let mockFlag = false
let mockSession = true
let mockScreenFocused = true
let mockLarge = false
let mockHeaderOffset = 42.5
let mockHasList = true
let mockHasRefresh = true
let mockScrollFailure: Error | undefined
let mockRefreshFailure: Error | undefined
let mockPost: PostProps | undefined
let mockPostKind: 'legacy' | 'v2' | undefined
let mockLatest: Record<string, unknown> | undefined
let mockFab: Record<string, unknown> | undefined
let mockSoftReset: (() => void) | undefined
let mockMounts = 0
let mockUnmounts = 0
let mockNavigationState: NodeState = {
  index: 0,
  routes: [{name: 'HomeTab', state: {index: 0, routes: [{name: 'Home'}]}}],
}
const mockRoot = {
  getParent(this: unknown) {
    mockTrace.push(['rootParent', this === mockRoot])
    return undefined
  },
  getState(this: unknown) {
    mockTrace.push(['routeState', this === mockRoot])
    return mockNavigationState
  },
}
const mockNavigation = {
  getParent(this: unknown) {
    mockTrace.push(['parent', this === mockNavigation])
    return mockRoot
  },
}
const mockList = {
  scrollToOffset(this: unknown, options: unknown) {
    mockTrace.push(['scroll', this === mockList, options])
    if (mockScrollFailure) throw mockScrollFailure
  },
}
const mockRefreshRef = {
  refresh(this: unknown) {
    mockTrace.push(['refresh', this === mockRefreshRef])
    if (mockRefreshFailure) throw mockRefreshFailure
    return Promise.resolve()
  },
}
const mockFeatures = {
  FollowingV2Enable: 'following_v2:enable',
  enabled(this: unknown, flag: string) {
    mockTrace.push(['flag', this === mockFeatures, flag])
    return mockFlag
  },
}
const mockAx = {
  features: mockFeatures,
  metric(this: unknown, name: string, value: unknown) {
    mockTrace.push(['metric', this === mockAx, name, value])
  },
}
const mockQueryClient = {}
const mockFeedback = {}
const mockSetHomeBadge = (value: boolean) => mockTrace.push(['badge', value])
const mockOpenComposer = (value: unknown) => {
  mockTrace.push(['compose', value])
  return 'ignored'
}
const mockKey = (feed: string) => {
  mockTrace.push(['key', feed])
  return ['post-feed', feed, {}]
}
const mockInvalidate = (client: unknown, key: unknown) => {
  mockTrace.push(['invalidate', client === mockQueryClient, key])
  return Promise.resolve()
}
const mockPostComponent = (kind: 'legacy' | 'v2') => (props: PostProps) => {
  const R = jest.requireActual<typeof import('react')>('react')
  R.useImperativeHandle(
    props.scrollElRef,
    () => (mockHasList ? mockList : (null as unknown as NativeList)),
    [mockHasList],
  )
  R.useImperativeHandle(
    props.ref,
    () => (mockHasRefresh ? mockRefreshRef : (null as unknown as FeedRef)),
    [mockHasRefresh],
  )
  R.useEffect(() => {
    mockMounts++
    return () => {
      mockUnmounts++
    }
  }, [])
  mockPost = props
  mockPostKind = kind
  return mockCreateElement(MockView, {testID: props.testID ?? 'feed-body'})
}
const mockLegacyPost = mockPostComponent('legacy')
const mockV2Post = mockPostComponent('v2')
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_E2E() {
    return mockE2E
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockSession}),
}))
jest.mock('#/alf', () => ({
  useTheme: () => ({palette: {white: '#fff'}}),
  useBreakpoints: () => ({gtMobile: mockLarge}),
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
  useIsFocused: () => mockScreenFocused,
}))
jest.mock('@tanstack/react-query', () => ({
  useQueryClient: () => mockQueryClient,
}))
jest.mock('#/lib/hooks/useOpenComposer', () => ({
  useOpenComposer: () => ({openComposer: mockOpenComposer}),
}))
jest.mock('#/components/hooks/useHeaderOffset', () => ({
  useHeaderOffset: () => mockHeaderOffset,
}))
jest.mock('#/state/homeBadge', () => ({
  useSetHomeBadge: () => mockSetHomeBadge,
}))
jest.mock('#/state/events', () => ({
  listenSoftReset: (callback: () => void) => {
    mockTrace.push(['listen'])
    mockSoftReset = callback
    return () => {
      if (mockSoftReset === callback) mockSoftReset = undefined
      mockTrace.push(['unlisten'])
    }
  },
}))
jest.mock('#/features/feedFeedback/FeedFeedback', () => ({
  useFeedFeedback: (...args: unknown[]) => {
    mockTrace.push(['feedback', ...args])
    return mockFeedback
  },
  FeedFeedbackProvider: ({
    children,
    value,
  }: PropsWithChildren<{value: unknown}>) => {
    mockTrace.push(['provider', value === mockFeedback])
    return children
  },
}))
jest.mock('#/view/com/util/MainScrollProvider', () => {
  const mockComponent = ({children}: PropsWithChildren) => children
  return {MainScrollProvider: mockComponent, make: mockComponent}
})
jest.mock('#/state/queries/LegacyPostFeedQuery', () => ({
  RQKEY: (feed: string) => mockKey(feed),
}))
jest.mock('#/state/queries/StructuredQueryKey', () => {
  const original = jest.requireMock<typeof import('#/state/queries/util')>(
    '#/state/queries/util',
  )
  return {
    ...jest.requireActual<typeof import('#/state/queries/StructuredQueryKey')>(
      '#/state/queries/StructuredQueryKey',
    ),
    truncateAndInvalidate: original.truncateAndInvalidate,
  }
})
jest.mock('#/state/queries/util', () => ({
  truncateAndInvalidate: (client: unknown, key: unknown) =>
    mockInvalidate(client, key),
}))
jest.mock('#/lib/constants', () => ({
  DISCOVER_FEED_URI: 'discover',
  VIDEO_FEED_URIS: ['video'],
}))
jest.mock('#/lexicons', () => ({
  app: {bsky: {feed: {defs: {contentModeVideo: {value: 'mode-video'}}}}},
}))
jest.mock('#/view/com/posts/LegacyPostFeed', () => ({
  get PostFeed() {
    return mockLegacyPost
  },
}))
jest.mock('#/features/followingV2/home/FollowingV2PostFeed', () => ({
  get PostFeed() {
    return mockV2Post
  },
}))
jest.mock('#/view/com/util/load-latest/LoadLatestBtn', () => {
  const Component = (props: Record<string, unknown>) => {
    mockLatest = props
    return mockCreateElement(MockView, {testID: 'latest'})
  }
  return {LoadLatestBtn: Component, make: Component}
})
jest.mock('#/view/com/util/fab/FAB', () => {
  const mockComponent = (props: Record<string, unknown>) => {
    mockFab = props
    return mockCreateElement(MockView, {testID: 'fab'})
  }
  return {FAB: mockComponent, make: mockComponent}
})
jest.mock('#/components/icons/SvgIconEditBig', () => ({
  EditBig_Stroke2_Corner2_Rounded: () => null,
}))

const i18n = setupI18n({
  locale: 'de',
  messages: {de: {VkLESX: 'Neue Posts DE', '49SEhe': 'Neuer Post DE'}},
})
const empty = () => mockCreateElement(MockView, {testID: 'empty'})
const end = () => mockCreateElement(MockView, {testID: 'end'})
const saved = {id: 'saved', type: 'feed', value: 'feedgen|a', pinned: true}
const params = {
  mergeFeedEnabled: true,
  mergeFeedSources: ['a'],
  feedCacheKey: 'discover',
}
const feedInfo = {type: 'feed', uri: 'discover', contentMode: undefined}
const base = {
  testID: 'page',
  feed: 'feedgen|a',
  feedParams: params,
  isPageFocused: true,
  isPageAdjacent: false,
  renderEmptyState: empty,
  renderEndOfFeed: end,
  savedFeedConfig: saved,
  feedInfo,
} as unknown as Props
const readPost = () => mockPost
const readLatest = () => mockLatest
const actionTrace = () =>
  mockTrace.filter(event =>
    [
      'scroll',
      'refresh',
      'key',
      'invalidate',
      'metric',
      'badge',
      'parent',
      'rootParent',
      'routeState',
      'compose',
    ].includes(event[0] as string),
  )
const flagTrace = () => mockTrace.filter(event => event[0] === 'flag')

beforeEach(() => {
  mockNative = true
  mockE2E = false
  mockFlag = false
  mockSession = true
  mockScreenFocused = true
  mockLarge = false
  mockHeaderOffset = 42.5
  mockHasList = true
  mockHasRefresh = true
  mockScrollFailure = mockRefreshFailure = undefined
  mockNavigationState = {
    index: 0,
    routes: [{name: 'HomeTab', state: {index: 0, routes: [{name: 'Home'}]}}],
  }
  mockTrace.length = 0
  mockPost = mockLatest = mockFab = undefined
  mockPostKind = undefined
  mockSoftReset = undefined
  mockMounts = mockUnmounts = 0
})

describe.each([
  ['legacy migration', Legacy, 'legacy'],
  ['v2 migration', V2, 'v2'],
] as const)('%s FeedPage', (_name, Component, kind) => {
  const element = (props: Props = base) =>
    mockCreateElement(I18nProvider, {i18n}, mockCreateElement(Component, props))
  const cases = [false, true].flatMap(native =>
    [false, true].flatMap(session =>
      [false, true].flatMap(focused =>
        [false, true].flatMap(adjacent =>
          [false, true].map(screenFocused => ({
            native,
            session,
            focused,
            adjacent,
            screenFocused,
          })),
        ),
      ),
    ),
  )
  test.each(cases)(
    'preserves initial mount, focus, prefetch and active state $native $session $focused $adjacent $screenFocused',
    ({native, session, focused, adjacent, screenFocused}) => {
      mockNative = native
      mockSession = session
      mockScreenFocused = screenFocused
      const p = {...base, isPageFocused: focused, isPageAdjacent: adjacent}
      const result = render(element(p))
      if (!focused && !adjacent) {
        expect(result.getByTestId('page')).toBeTruthy()
        expect(readPost()).toBeUndefined()
        expect(mockTrace).toEqual([])
        return
      }
      expect(result.getByTestId('page-feed')).toBeTruthy()
      expect(mockPostKind).toBe(kind)
      expect(readPost()).toMatchObject({
        testID: 'page-feed',
        enabled: focused || (native && adjacent),
        feed: base.feed,
        pollInterval: 60000,
        disablePoll: !focused,
        headerOffset: 42.5,
        isVideoFeed: false,
      })
      expect(readPost()?.feedParams).toBe(params)
      expect(readPost()?.savedFeedConfig).toBe(saved)
      expect(readPost()?.renderEmptyState).toBe(empty)
      expect(readPost()?.renderEndOfFeed).toBe(end)
      if (kind === 'v2')
        expect(readPost()?.isActive).toBe(focused && screenFocused)
      else expect(Object.hasOwn(readPost()!, 'isActive')).toBe(false)
      expect(result.getByTestId('page').props.dataSet).toEqual({nosnippet: ''})
      expect(mockTrace).toContainEqual(['feedback', feedInfo, session, 'feed'])
      expect(mockTrace).toContainEqual(['provider', true])
      expect(mockTrace.filter(event => event[0] === 'badge')).toEqual(
        focused ? [['badge', false]] : [],
      )
      expect(mockSoftReset !== undefined).toBe(focused)
      expect(flagTrace()).toEqual([])
      expect(result.queryByTestId('fab') !== null).toBe(session)
      if (session) {
        expect(mockFab?.accessibilityLabel).toBe('Neuer Post DE')
        expect((mockFab?.onPress as () => void)()).toBeUndefined()
        expect(mockTrace.at(-1)).toEqual(['compose', {logContext: 'Fab'}])
      }
    },
  )
  test('mounts a cold page when it becomes adjacent and never remounts it on leaving', () => {
    const cold = {...base, isPageFocused: false, isPageAdjacent: false}
    const result = render(element(cold))
    expect(readPost()).toBeUndefined()
    result.rerender(element({...cold, isPageAdjacent: true}))
    const initial = readPost()!
    expect(mockMounts).toBe(1)
    expect(initial.enabled).toBe(true)
    result.rerender(element(cold))
    expect(mockMounts).toBe(1)
    expect(mockUnmounts).toBe(0)
    expect(readPost()?.enabled).toBe(false)
    expect(readPost()?.scrollElRef).toBe(initial.scrollElRef)
    expect(readPost()?.onHasNew).toBe(initial.onHasNew)
    if (kind === 'v2') expect(readPost()?.ref).toBe(initial.ref)
    result.rerender(element({...cold, isPageFocused: true}))
    expect(mockMounts).toBe(1)
    expect(mockSoftReset).toBeDefined()
    result.rerender(element(cold))
    expect(mockSoftReset).toBeUndefined()
    expect(mockTrace).toContainEqual(['unlisten'])
  })
  test.each([
    [true, false, false, false, true, 2],
    [true, false, true, false, false, 1],
    [false, false, true, false, false, 1],
    [false, true, true, false, true, 1],
    [false, false, false, false, true, 1],
    [true, false, false, true, false, 0],
    [false, true, false, true, true, 0],
  ] as const)(
    'preserves independent load-latest gate and exposure %s %s %s %s',
    (native, large, flag, e2e, visible, flagCalls) => {
      mockNative = native
      mockLarge = large
      mockFlag = flag
      mockE2E = e2e
      const result = render(element())
      expect(result.queryByTestId('latest')).toBeNull()
      expect(flagTrace()).toEqual([])
      mockTrace.length = 0
      act(() => readPost()!.onScrolledDownChange(true))
      expect(result.queryByTestId('latest') !== null).toBe(visible)
      expect(flagTrace()).toEqual(
        Array.from({length: flagCalls}, () => [
          'flag',
          true,
          'following_v2:enable',
        ]),
      )
      if (visible) expect(readLatest()?.label).toBe('Neue Posts DE')
    },
  )
  test('preserves refresh order and exact legacy/v2 refresh mechanism', () => {
    const result = render(element())
    act(() => readPost()!.onHasNew(true))
    expect(readPost()?.disablePoll).toBe(true)
    expect(readLatest()?.showIndicator).toBe(true)
    expect(mockTrace).toContainEqual(['badge', true])
    mockTrace.length = 0
    act(() => (readLatest()?.onPress as () => void)())
    const refresh =
      kind === 'legacy'
        ? [
            ['key', base.feed],
            ['invalidate', true, ['post-feed', base.feed, {}]],
          ]
        : [['refresh', true]]
    expect(actionTrace()).toEqual([
      ['scroll', true, {animated: true, offset: -42.5}],
      ...refresh,
      [
        'metric',
        true,
        'feed:refresh',
        {feedType: 'feedgen', feedUrl: base.feed, reason: 'load-latest'},
      ],
      ['badge', false],
    ])
    expect(readPost()?.disablePoll).toBe(false)
    expect(result.queryByTestId('latest')).toBeNull()
    mockTrace.length = 0
    act(() => mockSoftReset?.())
    expect(actionTrace()).toEqual([
      ['parent', true],
      ['parent', true],
      ['rootParent', true],
      ['routeState', true],
      ['scroll', true, {animated: true, offset: -42.5}],
      ...refresh,
      [
        'metric',
        true,
        'feed:refresh',
        {feedType: 'feedgen', feedUrl: base.feed, reason: 'soft-reset'},
      ],
    ])
    mockNavigationState = {
      index: 0,
      routes: [
        {name: 'HomeTab', state: {index: 0, routes: [{name: 'PostThread'}]}},
      ],
    }
    mockTrace.length = 0
    act(() => mockSoftReset?.())
    expect(actionTrace()).toEqual([
      ['parent', true],
      ['parent', true],
      ['rootParent', true],
      ['routeState', true],
    ])
  })
  test('retains the refresh path with missing list and imperative refs', () => {
    mockHasList = false
    mockHasRefresh = false
    render(element())
    act(() => readPost()!.onHasNew(true))
    mockTrace.length = 0
    act(() => (readLatest()?.onPress as () => void)())
    expect(actionTrace()).toEqual([
      ...(kind === 'legacy'
        ? [
            ['key', base.feed],
            ['invalidate', true, ['post-feed', base.feed, {}]],
          ]
        : []),
      [
        'metric',
        true,
        'feed:refresh',
        {feedType: 'feedgen', feedUrl: base.feed, reason: 'load-latest'},
      ],
      ['badge', false],
    ])
  })
  test('propagates raw synchronous refresh-path failure before clearing the badge or logging completion', () => {
    render(element())
    act(() => readPost()!.onHasNew(true))
    const failure = new Error('scroll failed')
    mockScrollFailure = failure
    mockTrace.length = 0
    expect(() => (readLatest()?.onPress as () => void)()).toThrow(failure)
    expect(actionTrace()).toEqual([
      ['scroll', true, {animated: true, offset: -42.5}],
    ])
    expect(readPost()?.disablePoll).toBe(true)
  })
  test.each([
    [true, 'video', undefined, true],
    [true, 'other', 'mode-video', true],
    [false, 'video', 'mode-video', false],
    [true, 'other', undefined, false],
  ] as const)(
    'preserves video classification and raw absent ID %s %s %s',
    (native, uri, contentMode, video) => {
      mockNative = native
      const read: string[] = []
      const info = {
        get uri() {
          read.push('uri')
          return uri
        },
        get contentMode() {
          read.push('contentMode')
          return contentMode
        },
      }
      const p = {
        ...base,
        testID: undefined,
        feedInfo: info,
        feedParams: undefined,
        renderEndOfFeed: undefined,
        savedFeedConfig: undefined,
      } as unknown as Props
      const result = render(element(p))
      expect(result.getByTestId('feed-body')).toBeTruthy()
      expect(readPost()?.testID).toBeUndefined()
      expect(readPost()?.isVideoFeed).toBe(video)
      expect(readPost()?.feedParams).toBeUndefined()
      expect(readPost()?.renderEndOfFeed).toBeUndefined()
      expect(readPost()?.savedFeedConfig).toBeUndefined()
      for (const field of [
        'testID',
        'feedParams',
        'renderEndOfFeed',
        'savedFeedConfig',
      ])
        expect(Object.hasOwn(readPost()!, field)).toBe(true)
      expect(read).toContain('uri')
      expect(read).toContain('contentMode')
    },
  )
})
