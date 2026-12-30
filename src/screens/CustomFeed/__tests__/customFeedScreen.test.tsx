import {createElement, isValidElement} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {CustomFeedScreen, CustomFeedScreenInner} from '#/screens/CustomFeed'
import {CustomFeedLikedByScreen} from '../CustomFeedLikedBy'

const mockTrace: unknown[] = []
const mockRefetch = function (this: unknown) {
  mockTrace.push(['refetch', this === undefined || this === globalThis])
  return Promise.resolve()
}
const mockQueryClient = {id: 'synthetic-query-client'}
const mockDescription = {
  text: 'synthetic description',
  facets: [],
  [Symbol('description')]: true,
}
const mockInfo = {
  type: 'feed',
  uri: 'at://did:plc:abc/app.bsky.feed.generator/test',
  creatorDid: 'DID:PLC:OTHER',
  creatorHandle: 'other.example',
  displayName: 'Synthetic feed',
  description: mockDescription,
  contentMode: 'normal',
}
let mockFeedInfo: typeof mockInfo | undefined = mockInfo
let mockPreferences: object | undefined = {savedFeeds: []}
let mockError: unknown = null
let mockResolved: {uri: string} | undefined = {uri: mockInfo.uri}
let mockRefetching = false
let mockFocused = true
let mockNative = true
let mockHasSession = true
let mockPostProps: Record<string, unknown> | undefined
let mockHeaderProps: Record<string, unknown> | undefined
let mockErrorProps: Record<string, unknown> | undefined
let mockLoadProps: Record<string, unknown> | undefined
let mockFabProps: Record<string, unknown> | undefined
let mockSoftReset: (() => void) | undefined
const mockList = {
  scrollToOffset: function (this: unknown, opts: unknown) {
    mockTrace.push([
      'scroll',
      this === mockList,
      opts,
      Object.keys(opts as object),
    ])
  },
}
const mockScrollRef = {current: mockList as typeof mockList | null}
const mockFeedback = {id: 'synthetic-feedback'}
const mockComposer = (opts: unknown) => mockTrace.push(['composer', opts])
function mockUseInfo(props: unknown) {
  mockTrace.push(['info', props])
  return {data: mockFeedInfo}
}
jest.mock('#/state/queries/feedQueries', () => ({
  useFeedSourceInfoQuery: mockUseInfo,
}))
jest.mock('#/state/queries/feedSourceInfo', () => ({
  useFeedSourceInfoQuery: mockUseInfo,
}))
jest.mock('#/state/queries/resolveUri', () => ({
  useResolveUriQuery: (uri: string) => {
    mockTrace.push(['resolve', uri])
    return {
      get error() {
        mockTrace.push('error')
        return mockError
      },
      get data() {
        mockTrace.push('data')
        return mockResolved
      },
      get refetch() {
        mockTrace.push('refetch:get')
        return mockRefetch
      },
      get isRefetching() {
        mockTrace.push('refetching:get')
        return mockRefetching
      },
    }
  },
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => {
    mockTrace.push('preferences')
    return {data: mockPreferences}
  },
}))
jest.mock('#/state/queries/LegacyPostFeedQuery', () => ({
  RQKEY: (feed: string) => {
    mockTrace.push(['key', feed])
    return ['post-feed', feed, {}]
  },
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
  truncateAndInvalidate: (client: unknown, key: unknown) => {
    mockTrace.push(['truncate', client === mockQueryClient, key])
    return Promise.resolve()
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockHasSession}),
}))
jest.mock('#/state/events', () => ({
  listenSoftReset: (fn: () => void) => {
    mockTrace.push('listen')
    mockSoftReset = fn
    return () => {
      mockTrace.push('unlisten')
      mockSoftReset = undefined
    }
  },
}))
jest.mock('#/lib/hooks/useOpenComposer', () => ({
  useOpenComposer: () => ({openComposer: mockComposer}),
}))
jest.mock('#/lib/hooks/useSetTitle', () => ({
  useSetTitle: (title: string) => mockTrace.push(['title', title]),
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (error: unknown) => {
    mockTrace.push(['clean', error])
    return String(error)
  },
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/lib/constants', () => ({
  TRENDING_DID: 'did:plc:trending',
  TRENDING_HANDLE: 'trending.example',
  VIDEO_FEED_URIS: ['at://did:plc:abc/app.bsky.feed.generator/video'],
}))
jest.mock('#/lexicons', () => ({
  app: {bsky: {feed: {defs: {contentModeVideo: {value: 'video'}}}}},
}))
jest.mock('#/alf', () => ({useTheme: () => ({palette: {white: '#fff'}})}))
jest.mock('@react-navigation/native', () => ({useIsFocused: () => mockFocused}))
jest.mock('react-native-reanimated', () => ({
  useAnimatedRef: () => mockScrollRef,
}))
jest.mock('@tanstack/react-query', () => ({
  useQueryClient: () => mockQueryClient,
}))
jest.mock('#/features/feedFeedback/FeedFeedback', () => ({
  useFeedFeedback: (info: unknown, hasSession: boolean, context: string) => {
    mockTrace.push(['feedback', info === mockFeedInfo, hasSession, context])
    return mockFeedback
  },
  FeedFeedbackProvider: ({
    value,
    children,
  }: {
    value: unknown
    children: React.ReactNode
  }) => {
    mockTrace.push(['provider', value === mockFeedback])
    return children
  },
}))
jest.mock('#/components/Layout', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Screen: RN.View,
    Content: RN.View,
    Header: {
      Outer: RN.View,
      BackButton: RN.View,
      Content: RN.View,
      TitleText: RN.Text,
      Slot: RN.View,
    },
  }
})
jest.mock('#/screens/CustomFeed/components/CustomFeedHeader', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  const make = (p: Record<string, unknown>) => {
    mockHeaderProps = p
    return R.createElement(RN.View, {testID: 'header'})
  }
  const skeleton = () => R.createElement(RN.View, {testID: 'header-skeleton'})
  return {
    make,
    CustomFeedHeader: make,
    Skeleton: {make: skeleton},
    Skeleton$make: skeleton,
    CustomFeedHeaderSkeleton: skeleton,
  }
})
jest.mock('#/components/PostFeedSkeleton', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    PostFeedSkeleton: () => R.createElement(View, {testID: 'feed-skeleton'}),
  }
})
jest.mock('#/view/com/posts/LegacyPostFeed', () => ({
  PostFeed: (p: Record<string, unknown>) => {
    mockPostProps = p
    return (p.renderEmptyState as () => React.ReactNode)()
  },
}))
jest.mock('#/view/com/util/EmptyState', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const mockComponentAlias = (p: {message: string}) =>
    R.createElement(Text, null, p.message)
  return {
    EmptyState: mockComponentAlias,
    make: mockComponentAlias,
  }
})
jest.mock('#/view/com/util/error/LegacyErrorScreen', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const mockComponentAlias = (p: Record<string, unknown>) => {
    'use no memo'
    mockErrorProps = p
    return R.createElement(Text, null, String(p.message))
  }
  return {
    ErrorScreen: mockComponentAlias,
    make: mockComponentAlias,
  }
})
jest.mock('#/view/com/util/load-latest/LoadLatestBtn', () => {
  const Component = (p: Record<string, unknown>) => {
    mockLoadProps = p
    return null
  }
  return {LoadLatestBtn: Component, make: Component}
})
jest.mock('#/view/com/util/fab/FAB', () => {
  const mockComponent = (p: Record<string, unknown>) => {
    mockFabProps = p
    return null
  }
  return {FAB: mockComponent, make: mockComponent}
})
jest.mock('#/view/com/post-thread/PostLikedByList', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const PostLikedBy = ({uri}: {uri: string}) => R.createElement(Text, null, uri)
  return {PostLikedBy, make: PostLikedBy}
})
function normalize(v: unknown): unknown {
  if (typeof v === 'function') return '[function]'
  if (isValidElement(v))
    return {
      type: typeof v.type === 'string' ? v.type : 'component',
      props: normalize(v.props),
    }
  if (Array.isArray(v)) return v.map(normalize)
  if (v && typeof v === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(v).map(key => [key, normalize(Reflect.get(v, key))]),
    )
  return v
}
function reset() {
  mockTrace.length = 0
  mockError = null
  mockResolved = {uri: mockInfo.uri}
  mockRefetching = false
  mockFocused = true
  mockNative = true
  mockHasSession = true
  mockFeedInfo = mockInfo
  mockPreferences = {savedFeeds: []}
  mockPostProps = undefined
  mockHeaderProps = undefined
  mockErrorProps = undefined
  mockLoadProps = undefined
  mockFabProps = undefined
  mockSoftReset = undefined
  mockScrollRef.current = mockList
}
type Scenario =
  | 'error'
  | 'refetch'
  | 'unresolved'
  | 'preferences'
  | 'info'
  | 'ready'
  | 'tracking'
async function route(
  Component: typeof CustomFeedScreen,
  scenario: Scenario,
  locale: 'en' | 'de',
  cacheKey?: 'discover' | 'explore',
) {
  reset()
  if (scenario === 'error') mockError = 'synthetic-error'
  if (scenario === 'refetch') {
    mockError = 'synthetic-error'
    mockRefetching = true
    mockResolved = undefined
  }
  if (scenario === 'unresolved') mockResolved = undefined
  if (scenario === 'preferences') mockPreferences = undefined
  if (scenario === 'info') mockFeedInfo = undefined
  let cacheReads = 0
  const params = {
    name: 'example.test',
    rkey: 'test',
    get feedCacheKey() {
      cacheReads++
      return cacheKey
    },
  }
  const props = {route: {params}} as Parameters<typeof Component>[0]
  const i18n = setupI18n({locale, messages: {en: {}, de}})
  const screen = render(
    createElement(I18nProvider, {i18n}, createElement(Component, props)),
  )
  if (scenario === 'error')
    act(() => {
      ;(mockErrorProps?.onPressTryAgain as () => void)()
    })
  const initialFeedParams = mockPostProps?.feedParams
  if (scenario === 'tracking')
    await act(async () => {
      screen.rerender(
        createElement(I18nProvider, {i18n}, createElement(Component, props)),
      )
      await Promise.resolve()
    })
  const out = {
    tree: normalize(screen.toJSON()),
    post: normalize(mockPostProps),
    header: normalize(mockHeaderProps),
    error: normalize(mockErrorProps),
    cacheReads,
    stableFeedParams: initialFeedParams === mockPostProps?.feedParams,
  }
  screen.unmount()
  return {...out, trace: [...mockTrace]}
}
function inner(
  Component: typeof CustomFeedScreenInner,
  locale: 'en' | 'de',
  native: boolean,
  trending: boolean,
  session: boolean,
  focused: boolean,
  mode: 'normal' | 'video' | 'known',
) {
  reset()
  mockNative = native
  mockHasSession = session
  mockFocused = focused
  mockFeedInfo = {
    ...mockInfo,
    creatorDid: trending ? 'DID:PLC:TRENDING' : mockInfo.creatorDid,
    contentMode: mode === 'video' ? 'video' : 'normal',
    uri:
      mode === 'known'
        ? 'at://did:plc:abc/app.bsky.feed.generator/video'
        : mockInfo.uri,
  }
  const feedParams = {feedCacheKey: 'explore' as const}
  const props = {
    preferences: mockPreferences,
    feedInfo: mockFeedInfo,
    feedParams,
  } as unknown as Parameters<typeof Component>[0]
  const i18n = setupI18n({locale, messages: {en: {}, de}})
  const screen = render(
    createElement(I18nProvider, {i18n}, createElement(Component, props)),
  )
  const initial = {
    tree: normalize(screen.toJSON()),
    post: normalize(mockPostProps),
    header: normalize(mockHeaderProps),
    fab: normalize(mockFabProps),
    feedbackIdentity: mockHeaderProps?.info === mockFeedInfo,
    feedParamsIdentity: mockPostProps?.feedParams === feedParams,
    descriptionIdentity:
      mockPostProps?.description === (trending ? mockDescription : undefined),
  }
  act(() => {
    ;(mockPostProps?.onHasNew as (b: boolean) => void)(true)
    ;(mockPostProps?.onScrolledDownChange as (b: boolean) => void)(true)
  })
  const active = {
    post: normalize(mockPostProps),
    latest: normalize(mockLoadProps),
  }
  act(() => {
    ;(mockLoadProps?.onPress as () => void)()
    if (mockFabProps) (mockFabProps.onPress as () => void)()
  })
  act(() => {
    mockScrollRef.current = null
    mockSoftReset?.()
  })
  const after = normalize(mockPostProps)
  screen.unmount()
  return {initial, active, after, trace: [...mockTrace]}
}
test('route failure eagerly reads tracked fields and retry calls original receiver', async () => {
  const result = await route(CustomFeedScreen, 'error', 'en')
  expect(result.trace).toEqual([
    ['resolve', 'at://example.test/app.bsky.feed.generator/test'],
    'error',
    'data',
    'refetch:get',
    'refetching:get',
    ['clean', 'synthetic-error'],
    ['refetch', true],
  ])
  expect(result.error).toEqual(
    expect.objectContaining({
      showHeader: true,
      title: 'Could not load feed',
      message: 'synthetic-error',
    }),
  )
  expect(result.cacheReads).toBe(1)
})
test.each(['refetch', 'unresolved', 'preferences', 'info'] as const)(
  'root waiting state %s',
  async scenario => {
    const result = await route(CustomFeedScreen, scenario, 'de', 'explore')
    expect(result.error).toBeUndefined()
    expect(result.post).toBeUndefined()
    expect(result.trace).toContain('refetching:get')
  },
)
test('ready route forwards resolved URI and caches the feed parameters', async () => {
  const result = await route(CustomFeedScreen, 'ready', 'en', 'discover')
  expect(result.post).toEqual(
    expect.objectContaining({
      feed: 'feedgen|' + mockInfo.uri,
      feedParams: {feedCacheKey: 'discover'},
      enabled: true,
      pollInterval: 60000,
      disablePoll: false,
    }),
  )
  expect(result.trace).toContainEqual(['info', {uri: mockInfo.uri}])
  expect(
    (await route(CustomFeedScreen, 'tracking', 'en', 'discover'))
      .stableFeedParams,
  ).toBe(true)
})
test.each([false, true])(
  'native=%s feed scroll and video mode controls',
  native => {
    for (const mode of ['normal', 'video', 'known'] as const) {
      const result = inner(
        CustomFeedScreenInner,
        'de',
        native,
        true,
        true,
        true,
        mode,
      )
      const expectedFeed =
        'feedgen|' +
        (mode === 'known'
          ? 'at://did:plc:abc/app.bsky.feed.generator/video'
          : mockInfo.uri)
      expect(result.initial.post).toEqual(
        expect.objectContaining({
          isVideoFeed: native && mode !== 'normal',
          feed: expectedFeed,
          disablePoll: false,
        }),
      )
      expect(result.initial.feedbackIdentity).toBe(true)
      expect(result.initial.feedParamsIdentity).toBe(true)
      expect(result.initial.descriptionIdentity).toBe(true)
      expect(result.active.post).toEqual(
        expect.objectContaining({disablePoll: true}),
      )
      expect(result.active.latest).toEqual(
        expect.objectContaining({showIndicator: true}),
      )
      expect(result.after).toEqual(
        expect.objectContaining({disablePoll: false}),
      )
      expect(result.trace).toContainEqual([
        'scroll',
        true,
        {animated: native, offset: 0},
        ['animated', 'offset'],
      ])
      expect(
        result.trace.filter(x => Array.isArray(x) && x[0] === 'truncate'),
      ).toEqual([
        ['truncate', true, ['post-feed', expectedFeed, {}]],
        ['truncate', true, ['post-feed', expectedFeed, {}]],
      ])
      expect(result.trace).toContainEqual(['composer', {logContext: 'Fab'}])
      expect(result.trace).toContain('unlisten')
    }
  },
)
test('unfocused signed-out non-trending feed has no compose/soft reset or description', () => {
  const result = inner(
    CustomFeedScreenInner,
    'en',
    true,
    false,
    false,
    false,
    'normal',
  )
  expect(result.initial.fab).toBeUndefined()
  expect(result.initial.descriptionIdentity).toBe(true)
  expect(result.trace).not.toContain('listen')
  expect(result.trace).not.toContainEqual(['composer', {logContext: 'Fab'}])
})
test('liked-by route constructs original generator URI', () => {
  const i18n = setupI18n({locale: 'de', messages: {de}})
  const props = {
    route: {params: {name: 'did:plc:abc', rkey: 'test'}},
  } as Parameters<typeof CustomFeedLikedByScreen>[0]
  const screen = render(
    createElement(
      I18nProvider,
      {i18n},
      createElement(CustomFeedLikedByScreen, props),
    ),
  )
  expect(
    screen.getByText('at://did:plc:abc/app.bsky.feed.generator/test'),
  ).toBeTruthy()
  expect(screen.getByText('Mit „Gefällt mir“ markiert von')).toBeTruthy()
})
