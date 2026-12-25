import {createElement, isValidElement} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {SavedFeeds} from '../../SavedFeeds'

type Feed = {
  id: string
  type: string
  value: string
  pinned: boolean
  [key: symbol]: unknown
}
type Props = Record<string, unknown>
type RenderItem = (f: Feed, d: React.ReactNode) => React.ReactNode
const marker = Symbol.for('saved-feed-sdk')
const feed = (
  id: string,
  type = 'feed',
  pinned = true,
  value = 'at://did:plc:abc/app.bsky.feed.generator/test',
): Feed => ({id, type, pinned, value, [marker]: id})
const timeline = () => feed('timeline', 'timeline', true, 'following')
const mockTrace: unknown[] = []
let mockA11y = false
let mockWide = false
let mockPending = false
let mockPrefs: {savedFeeds: Feed[]} | undefined
let mockSave: Props
let mockList: Props
let mockContent: Props
let mockFollowing: Props
let mockRecommended: Props
let mockPinned: Props[] = []
let mockUnpinned: Props[] = []
let mockReject = false
let mockBack = false
let mockCounter = 0
let mockSaved: Feed[] | undefined
const mockReason = {code: 42}
const mockScrollRef = {current: null}
const mockOffset = {value: 0}
const mockDragHandle = createElement('drag')
jest.mock('#/alf', () => ({
  useTheme: () => ({
    atoms: {
      border_contrast_low: {borderColor: '#ddd'},
      text_contrast_medium: {color: '#777'},
    },
  }),
  useBreakpoints: () => ({gtMobile: mockWide}),
  atoms: new Proxy({}, {get: (_, k) => ({[String(k)]: true})}),
}))
jest.mock('#/state/a11y', () => ({
  useA11y: () => ({screenReaderEnabled: mockA11y}),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockPrefs}),
  useOverwriteSavedFeedsMutation: () => {
    mockTrace.push('mutation')
    return {
      get mutateAsync() {
        mockTrace.push('mutateAsync')
        return (feeds: Feed[]) => {
          mockSaved = feeds
          mockTrace.push(['save', feeds])
          if (mockReject) {
            // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- raw JS rejection parity
            return Promise.reject(mockReason)
          }
          return Promise.resolve()
        }
      },
      get isPending() {
        mockTrace.push('isPending')
        return mockPending
      },
    }
  },
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => ({
    canGoBack() {
      mockTrace.push('canGoBack')
      return mockBack
    },
    goBack() {
      mockTrace.push('goBack')
    },
    navigate(v: string) {
      mockTrace.push(['navigate', v])
    },
  }),
}))
jest.mock('react-native-reanimated', () => ({
  useAnimatedRef: () => {
    mockTrace.push('scrollRef')
    return mockScrollRef
  },
  useScrollOffset: (ref: unknown) => {
    mockTrace.push(['offset', ref === mockScrollRef])
    return mockOffset
  },
}))
jest.mock('@atproto/common-web', () => {
  const actual = jest.requireActual('@atproto/common-web')
  return {
    ...actual,
    TID: {
      nextStr: () => {
        mockTrace.push('nextStr')
        return 'generated' + ++mockCounter
      },
      next: () => {
        mockTrace.push('next')
        return {
          toString: () => {
            mockTrace.push('toString')
            return 'generated' + ++mockCounter
          },
        }
      },
    },
  }
})
jest.mock('#/lib/constants', () => ({
  TIMELINE_SAVED_FEED: {
    type: 'timeline',
    value: 'following',
    pinned: true,
    [Symbol.for('saved-feed-sdk')]: 'timeline',
  },
  RECOMMENDED_SAVED_FEEDS: [
    {
      type: 'timeline',
      value: 'following',
      pinned: true,
      [Symbol.for('saved-feed-sdk')]: 'recommend',
    },
    {
      type: 'feed',
      value: 'at://did:plc:abc/app.bsky.feed.generator/test',
      pinned: false,
    },
  ],
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockTrace.push(['toast', ...args]),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockTrace.push(['error', ...args])},
}))
jest.mock('#/components/Layout', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Screen: View,
    Header: {
      Outer: View,
      BackButton: () => null,
      Content: View,
      TitleText: Text,
    },
    Content: (p: Props) => {
      mockContent = p
      return R.createElement(View, {}, p.children as React.ReactNode)
    },
  }
})
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: (p: Props) => {
      mockSave = p
      return R.createElement(View, {}, p.children as React.ReactNode)
    },
    ButtonText: Text,
    ButtonIcon: () => null,
  }
})
jest.mock('#/components/DraggableList', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const make = (p: Props) => {
    mockList = p
    return R.createElement(
      View,
      {},
      (p.data as Feed[]).map(f =>
        R.createElement(
          R.Fragment,
          {key: f.id},
          (p.renderItem as RenderItem)(f, mockDragHandle),
        ),
      ),
    )
  }
  return {make, SortableList: make}
})
jest.mock('#/components/Admonition', () => ({
  Admonition:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Link', () => ({
  InlineLinkText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/screens/Feeds/NoFollowingFeed', () => {
  const make = (p: Props) => {
    mockFollowing = p
    return null
  }
  return {make, NoFollowingFeed: make}
})
jest.mock('#/screens/Feeds/NoSavedFeedsOfAnyType', () => {
  const make = (p: Props) => {
    mockRecommended = p
    return null
  }
  return {make, NoSavedFeedsOfAnyType: make}
})
jest.mock('../savedFeedRows', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const pinned = (p: Props) => {
    mockPinned = mockPinned.filter(
      x => (x.feed as Feed).id !== (p.feed as Feed).id,
    )
    mockPinned.push(p)
    return R.createElement(Text, {}, (p.feed as Feed).id)
  }
  const unpinned = (p: Props) => {
    mockUnpinned = mockUnpinned.filter(
      x => (x.feed as Feed).id !== (p.feed as Feed).id,
    )
    mockUnpinned.push(p)
    return R.createElement(Text, {}, (p.feed as Feed).id)
  }
  const section = (p: Props) =>
    R.createElement(Text, {}, p.children as React.ReactNode)
  const invalid = (p: Props) =>
    R.createElement(
      Text,
      {},
      `invalid:${String(p.invalidCount)}:${String(p.removedCount)}`,
    )
  return {
    PinnedFeedItem: pinned,
    Pinned$make: pinned,
    UnpinnedFeedItem: unpinned,
    Unpinned$make: unpinned,
    SectionHeaderText: section,
    SectionHeader$make: section,
    InvalidFeedsNotice: invalid,
    InvalidNotice$make: invalid,
  }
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
      Reflect.ownKeys(v).map(k => [k, normalize(Reflect.get(v, k))]),
    )
  return v
}
type Scenario = {
  a11y: boolean
  locale: 'en' | 'de'
  feeds: Feed[] | undefined
  wide?: boolean
  pending?: boolean
  action?: 'reorder' | 'move' | 'following' | 'recommended' | 'invalid'
  reject?: boolean
  back?: boolean
}
function resetRows() {
  mockPinned = []
  mockUnpinned = []
  mockList = {}
  mockContent = {}
  mockFollowing = {}
  mockRecommended = {}
}
async function run(Component: typeof SavedFeeds, s: Scenario) {
  mockTrace.length = 0
  mockCounter = 0
  mockSaved = undefined
  mockSave = {}
  resetRows()
  mockA11y = s.a11y
  mockWide = !!s.wide
  mockPending = !!s.pending
  mockReject = !!s.reject
  mockBack = !!s.back
  mockPrefs = s.feeds === undefined ? undefined : {savedFeeds: s.feeds}
  const i18n = setupI18n({locale: s.locale, messages: {en: {}, de}})
  const screen = render(
    createElement(
      I18nProvider,
      {i18n},
      createElement(Component, {} as Parameters<typeof SavedFeeds>[0]),
    ),
  )
  const snapshot = () => ({
    tree: normalize(screen.toJSON()),
    disabled: mockSave.disabled,
    color: mockSave.color,
    label: mockSave.label,
    pinned: mockPinned.map(p => ({
      id: (p.feed as Feed).id,
      index: p.index,
      total: p.total,
      dragHandle: p.dragHandle === mockDragHandle,
      originalArray: p.currentFeeds === s.feeds,
    })),
    unpinned: mockUnpinned.map(p => (p.feed as Feed).id),
    scrolling: mockContent.scrollEnabled,
    ref: mockContent.ref === mockScrollRef,
    list: mockList.data
      ? (mockList.data as Feed[]).map(f =>
          (mockList.keyExtractor as (f: Feed) => string)(f),
        )
      : undefined,
    offset: mockList.scrollOffset === mockOffset,
    following: !!mockFollowing.onAddFeed,
    recommended: !!mockRecommended.onAddRecommendedFeeds,
  })
  const initial = snapshot()
  let during: unknown
  let stableDragDependencies: boolean | undefined
  if (s.action === 'reorder') {
    const keyExtractor = mockList.keyExtractor
    const pinned = mockList.data
    const callbacks = [
      mockList.onDragStart,
      mockList.onDragEnd,
      mockList.onReorder,
      mockList.renderItem,
    ]
    const start = mockList.onDragStart as () => void
    const stop = mockList.onDragEnd as () => void
    act(start)
    during = snapshot()
    stableDragDependencies =
      keyExtractor === mockList.keyExtractor &&
      pinned === mockList.data &&
      callbacks.every(
        (callback, i) =>
          callback ===
          [
            mockList.onDragStart,
            mockList.onDragEnd,
            mockList.onReorder,
            mockList.renderItem,
          ][i],
      )
    act(stop)
    const callback = mockList.onReorder as (feeds: Feed[]) => void
    const reordered = [...(mockList.data as Feed[])].reverse()
    reordered[Symbol.iterator] = function () {
      mockTrace.push('reordered iterator')
      return Array.prototype.values.call(this)
    }
    resetRows()
    act(() => callback(reordered))
  } else if (s.action === 'move') {
    const move = mockPinned[1].onMoveUp as () => void
    resetRows()
    act(move)
    const down = mockPinned[0].onMoveDown as () => void
    resetRows()
    act(down)
  } else if (s.action === 'following' || s.action === 'recommended') {
    const add = (
      s.action === 'following'
        ? mockFollowing.onAddFeed
        : mockRecommended.onAddRecommendedFeeds
    ) as () => void
    resetRows()
    act(add)
  }
  const changed = snapshot()
  let timing: unknown[] = []
  if (s.action) {
    await act(async () => {
      let settled = false
      const pending = (mockSave.onPress as () => Promise<void>)().then(() => {
        settled = true
      })
      for (let i = 0; i < 8; i++) {
        timing.push([i, settled, mockTrace.length])
        await Promise.resolve()
      }
      await pending
    })
  }
  screen.unmount()
  return {
    stableDragDependencies,
    initial,
    during,
    changed,
    trace: mockTrace.slice(),
    saved: mockSaved as Feed[] | undefined,
    timing,
  }
}
const ordinary = () => [timeline(), feed('two'), feed('three', 'feed', false)]
it('distinguishes loading, accessible and sortable ready states without conflating save pending', async () => {
  for (const a11y of [true, false])
    for (const locale of ['en', 'de'] as const)
      for (const feeds of [
        undefined,
        [],
        ordinary(),
        [feed('missing')],
        [feed('invalid', 'feed', true, 'bad')],
      ]) {
        const scenario = {
          a11y,
          locale,
          feeds,
          wide: a11y,
          pending: locale === 'de',
        }
        const {initial, trace} = await run(SavedFeeds, scenario)
        if (feeds === undefined) {
          expect(initial.disabled).toBeUndefined()
          expect(trace).toEqual([])
        } else {
          expect(initial.disabled).toBe(true)
          expect(initial.color).toBe('secondary')
          expect(initial.pinned.map(p => p.id)).toEqual(
            feeds.filter(f => f.pinned).map(f => f.id),
          )
          expect(initial.unpinned).toEqual(
            feeds.filter(f => !f.pinned).map(f => f.id),
          )
          expect(initial.recommended).toBe(feeds.length === 0)
          expect(initial.following).toBe(
            feeds.length > 0 && feeds.every(f => f.type !== 'timeline'),
          )
          expect(initial.ref).toBe(!a11y)
          expect(trace.slice(0, 3)).toEqual([
            'mutation',
            'mutateAsync',
            'isPending',
          ])
          expect(trace.includes('scrollRef')).toBe(!a11y)
        }
      }
})
it('uses native iterable reorder, disables scrolling only during drag and saves raw records', async () => {
  const feeds = ordinary()
  const result = await run(SavedFeeds, {
    a11y: false,
    feeds,
    locale: 'en',
    action: 'reorder',
    back: true,
  })
  expect(result.during).toMatchObject({scrolling: false})
  expect(result.stableDragDependencies).toBe(true)
  expect(result.changed).toMatchObject({
    scrolling: true,
    disabled: false,
    color: 'primary',
  })
  expect(result.saved).toEqual([feeds[1], feeds[0], feeds[2]])
  expect(result.saved?.[0]).toBe(feeds[1])
  expect(result.trace.filter(x => x === 'reordered iterator')).toHaveLength(1)
  expect(result.trace.slice(-2)).toEqual(['canGoBack', 'goBack'])
})
it('moves accessible rows and navigates to feeds if there is no back stack', async () => {
  const feeds = ordinary()
  const result = await run(SavedFeeds, {
    a11y: true,
    feeds,
    locale: 'en',
    action: 'move',
  })
  expect(result.changed).toMatchObject({disabled: false, color: 'primary'})
  expect(result.saved).toEqual(feeds)
  expect(result.saved).not.toBe(feeds)
  expect(result.trace.slice(-2)).toEqual(['canGoBack', ['navigate', 'Feeds']])
})
it('keeps the original following and recommended feed ID generation paths', async () => {
  const feeds = [feed('missing')]
  const following = await run(SavedFeeds, {
    a11y: true,
    feeds,
    locale: 'en',
    action: 'following',
  })
  expect(following.saved).toEqual([
    ...feeds,
    {
      type: 'timeline',
      value: 'following',
      pinned: true,
      id: 'generated1',
      [marker]: 'timeline',
    },
  ])
  expect(following.trace.filter(x => x === 'next' || x === 'toString')).toEqual(
    ['next', 'toString'],
  )
  const recommended = await run(SavedFeeds, {
    a11y: false,
    feeds: [],
    locale: 'en',
    action: 'recommended',
  })
  expect(recommended.saved?.map(f => f.id)).toEqual([
    'generated1',
    'generated2',
  ])
  expect(recommended.saved?.[0][marker]).toBe('recommend')
  expect(recommended.trace.filter(x => x === 'nextStr')).toHaveLength(2)
})
it('keeps invalid saves inert and preserves raw native mutation rejection identity', async () => {
  const invalid = await run(SavedFeeds, {
    a11y: true,
    feeds: [feed('invalid', 'feed', true, 'bad')],
    locale: 'en',
    action: 'invalid',
  })
  expect(invalid.saved).toBeUndefined()
  expect(invalid.changed.disabled).toBe(true)
  const rejected = await run(SavedFeeds, {
    a11y: false,
    feeds: ordinary(),
    locale: 'en',
    action: 'reorder',
    reject: true,
  })
  expect(rejected.trace).toContainEqual([
    'toast',
    'There was an issue contacting the server',
    {type: 'error'},
  ])
  expect(rejected.trace.at(-1)).toEqual([
    'error',
    'Failed to toggle pinned feed',
    {message: mockReason},
  ])
  const last = rejected.trace.at(-1) as [string, string, {message: unknown}]
  expect(last[2].message).toBe(mockReason)
  expect(rejected.trace).not.toContain('canGoBack')
})
