import {
  type ComponentProps,
  createContext as mockCreateContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactElement,
  useCallback as mockUseCallback,
  useState as mockUseState,
} from 'react'
import {View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {FollowingEndOfFeed} from '#/view/com/posts/FollowingEndOfFeed'
import {HomeScreenReady} from './HomeScreenReady'

type Props = ComponentProps<typeof HomeScreenReady>
type Feed = {
  feedDescriptor: string
  uri: string
  displayName: string
  savedFeed: {id: string; type: string; value: string; pinned: boolean}
}
type Page = ReactElement<{
  testID?: string
  feed?: string
  feedInfo?: Feed
  isPageFocused?: boolean
  isPageAdjacent?: boolean
  savedFeedConfig?: Feed['savedFeed']
  feedParams?: {mergeFeedEnabled: boolean; mergeFeedSources: string[]}
  renderEmptyState?: () => ReactElement
  renderEndOfFeed?: () => ReactElement
  preferences?: object
}>
type PagerProps = {
  ref?: React.Ref<typeof mockPagerMethods>
  testID: string
  initialPage?: number
  renderTabBar: (
    props: Record<string | symbol, unknown>,
  ) => ReactElement<Record<string | symbol, unknown>>
  onPageSelected: (index: number) => void
  onTabPressed?: (index: number) => void
  onPageScrollStateChanged?: (state: string) => void
  children: Page | Page[]
}
const mockTrace: unknown[][] = []
const mockPagerMethods = {
  setPage(this: unknown, index: number) {
    mockTrace.push(['setPage', this === mockPagerMethods, index])
  },
}
const mockAx = {
  metric(this: unknown, name: string, value: unknown) {
    mockTrace.push(['metric', this === mockAx, name, value])
  },
}
const mockHeader = {
  set(this: unknown, value: unknown) {
    mockTrace.push(['header', this === mockHeader, value])
  },
}
const mockSpringConfig = {damping: 20, stiffness: 90, overshootClamping: false}
const mockSpring = (target: number, config: unknown) => {
  mockTrace.push(['spring', target, config])
  return 42
}
const mockNotifications = (value: string) => {
  mockTrace.push(['notification', value])
  return Promise.resolve()
}
let mockPager: PagerProps
let mockSession = true
let mockDemo = false
let mockInitialSelection: string | null | undefined
let mockExternalSelect: (value: string | null | undefined) => void
let mockFocusCallbacks: (() => void | (() => void))[] = []
const mockSelection = mockCreateContext<{
  selected: string | null | undefined
  set: (value: string | null | undefined) => void
}>({selected: null, set: () => {}})

jest.mock('#/state/shell/selectedFeed', () => ({
  useSelectedFeed: () =>
    jest
      .requireActual<typeof import('react')>('react')
      .useContext(mockSelection).selected,
  useSetSelectedFeed: () =>
    jest
      .requireActual<typeof import('react')>('react')
      .useContext(mockSelection).set,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockSession}),
}))
jest.mock('#/storage/hooks/demoMode', () => ({
  useDemoMode: () => [mockDemo, jest.fn()],
}))
jest.mock('#/view/com/pager/Pager', () => ({
  Pager: (props: PagerProps) => {
    const R = jest.requireActual<typeof import('react')>('react')
    R.useImperativeHandle(props.ref, () => mockPagerMethods, [])
    mockPager = props
    return mockCreateElement(MockView, {testID: props.testID})
  },
}))
jest.mock('#/view/com/home/HomeHeader', () => {
  const component = () => null
  return {HomeHeader: component, make: component}
})
jest.mock('#/view/com/feeds/FeedPage', () => ({FeedPage: () => null}))
jest.mock('#/view/com/posts/FollowingEmptyState', () => {
  const Component = () => null
  return {FollowingEmptyState: Component, make: Component}
})
jest.mock('#/view/com/posts/CustomFeedEmptyState', () => {
  const Component = () => null
  return {CustomFeedEmptyState: Component, make: Component}
})
jest.mock('#/view/com/posts/FollowingEndOfFeed', () => ({
  FollowingEndOfFeed: () => null,
}))
jest.mock('#/screens/Home/NoFeedsPinned', () => {
  const component = () => null
  return {NoFeedsPinned: component, make: component}
})
jest.mock('#/view/com/util/MainScrollProvider', () => ({
  useHomeHeaderMode: () => mockHeader,
}))
jest.mock('#/lib/hooks/useSetTitle', () => ({
  useSetTitle: (value: unknown) => mockTrace.push(['title', value]),
}))
jest.mock('#/lib/hooks/useOTAUpdates', () => ({
  useOTAUpdates: () => mockTrace.push(['ota']),
}))
jest.mock('#/lib/notifications/notifications', () => ({
  useRequestNotificationsPermission: () => mockNotifications,
}))
jest.mock('#/state/events', () => ({
  emitSoftReset: () => mockTrace.push(['softReset']),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => mockAx,
}))
jest.mock('react-native-reanimated', () => ({
  withSpring: mockSpring,
  Reanimated3DefaultSpringConfig: mockSpringConfig,
}))
jest.mock('@react-navigation/native', () => ({
  useFocusEffect: (callback: () => void | (() => void)) => {
    const R = jest.requireActual<typeof import('react')>('react')
    mockFocusCallbacks.push(callback)
    R.useEffect(() => {
      const cleanup = callback()
      return typeof cleanup === 'function' ? () => cleanup() : undefined
    }, [callback])
  },
}))
jest.mock('#/lib/constants', () => ({
  TIMELINE_SAVED_FEED: {value: 'following'},
  DISCOVER_FEED_URI: 'discover',
  PROD_DEFAULT_FEED: (name: string) => 'prod-' + name,
}))

const i18n = setupI18n({locale: 'en', messages: {en: {}}})
const feeds: Feed[] = [
  {
    feedDescriptor: 'following',
    uri: 'following',
    displayName: 'Following',
    savedFeed: {id: 'f', type: 'timeline', value: 'following', pinned: true},
  },
  {
    feedDescriptor: 'feedgen|a',
    uri: 'a',
    displayName: 'Feed A',
    savedFeed: {id: 'a', type: 'feed', value: 'a', pinned: true},
  },
  {
    feedDescriptor: 'list|b',
    uri: 'b',
    displayName: 'List B',
    savedFeed: {id: 'b', type: 'list', value: 'b', pinned: true},
  },
]
const saved = feeds.map(item => item.savedFeed)
const prefs = (enabled?: boolean, savedFeeds = saved) => ({
  feedViewPrefs: {lab_mergeFeedEnabled: enabled},
  savedFeeds,
})
const input = (pinnedFeedInfos: Feed[], preferences = prefs()) =>
  ({
    route: {name: 'Home'},
    navigation: {},
    preferences,
    pinnedFeedInfos,
  }) as unknown as Props

function Wrapper({children}: PropsWithChildren) {
  const [selected, setSelection] = mockUseState(mockInitialSelection)
  mockExternalSelect = setSelection
  const set = mockUseCallback((value: string | null | undefined) => {
    mockTrace.push(['select', value])
    setSelection(value)
  }, [])
  return mockCreateElement(
    mockSelection.Provider,
    {value: {selected, set}},
    mockCreateElement(I18nProvider, {i18n}, children),
  )
}

const pages = (): Page[] =>
  Array.isArray(mockPager.children) ? mockPager.children : [mockPager.children]
const stateActions = () =>
  mockTrace.filter(event => !['title', 'ota'].includes(event[0] as string))

beforeEach(() => {
  mockDemo = false
  mockSession = true
  mockInitialSelection = null
  mockTrace.length = 0
  mockFocusCallbacks = []
})

describe('Home pager', () => {
  const Component = HomeScreenReady
  const modeCases = [false, true].flatMap(demo =>
    [false, true].flatMap(session =>
      [false, true].flatMap(empty =>
        [null, 'feedgen|a', 'invalid'].map(selected => ({
          demo,
          session,
          empty,
          selected,
        })),
      ),
    ),
  )
  test.each(modeCases)(
    'preserves mode, raw pager and page props $demo $session $empty $selected',
    ({demo, session, empty, selected}) => {
      mockDemo = demo
      mockSession = session
      mockInitialSelection = selected
      const pinned = empty ? [] : feeds
      const p = prefs(true)
      const result = render(mockCreateElement(Component, input(pinned, p)), {
        wrapper: Wrapper,
      })
      expect(result.getByTestId('homeScreen')).toBeTruthy()
      const expectedIndex = !empty && selected === 'feedgen|a' ? 1 : 0
      const expectedFeed = pinned[expectedIndex]
      expect(mockTrace.find(event => event[0] === 'title')).toEqual([
        'title',
        expectedFeed?.displayName,
      ])
      expect(mockTrace).toContainEqual(['notification', 'Home'])
      expect(mockPager.testID).toBe('homeScreen')
      if (demo) {
        expect(Object.keys(mockPager)).toEqual([
          'ref',
          'testID',
          'onPageSelected',
          'renderTabBar',
          'initialPage',
          'children',
        ])
        expect(mockPager.initialPage).toBe(expectedIndex)
        expect(pages().map(page => page.props.feed)).toEqual([
          'demo',
          'feedgen|prod-whats-hot',
        ])
        for (const page of pages()) {
          expect(page.props.feedInfo).toBe(pinned[0])
          expect(page.props.isPageFocused).toBe(true)
          expect(page.props.isPageAdjacent).toBe(false)
          expect(Object.hasOwn(page.props, 'feedInfo')).toBe(true)
        }
      } else if (session) {
        expect(Object.keys(mockPager)).toEqual([
          'ref',
          'testID',
          'initialPage',
          'onPageSelected',
          'onTabPressed',
          'onPageScrollStateChanged',
          'renderTabBar',
          'children',
        ])
        expect(mockPager.initialPage).toBe(expectedIndex)
        if (empty) {
          expect(pages()).toHaveLength(1)
          expect(pages()[0].props.preferences).toBe(p)
        } else {
          expect(pages().map(page => page.props.feed)).toEqual(
            feeds.map(feed => feed.feedDescriptor),
          )
          pages().forEach((page, index) => {
            expect(page.props.feedInfo).toBe(feeds[index])
            expect(page.props.isPageFocused).toBe(index === expectedIndex)
            expect(page.props.isPageAdjacent).toBe(
              Math.abs(expectedIndex - index) === 1,
            )
            if (index === 0) {
              expect(Object.keys(page.props)).toEqual([
                'testID',
                'isPageFocused',
                'isPageAdjacent',
                'feed',
                'feedParams',
                'renderEmptyState',
                'renderEndOfFeed',
                'feedInfo',
              ])
              expect(page.props.feedParams).toEqual({
                mergeFeedEnabled: true,
                mergeFeedSources: ['a', 'b'],
              })
              expect(page.props.renderEndOfFeed).toBe(FollowingEndOfFeed)
            } else {
              expect(Object.keys(page.props)).toEqual([
                'testID',
                'isPageFocused',
                'isPageAdjacent',
                'feed',
                'renderEmptyState',
                'savedFeedConfig',
                'feedInfo',
              ])
              expect(page.props.savedFeedConfig).toBe(feeds[index].savedFeed)
            }
            expect(page.props.renderEmptyState?.()).toBeTruthy()
          })
        }
      } else {
        expect(Object.keys(mockPager)).toEqual([
          'testID',
          'onPageSelected',
          'onPageScrollStateChanged',
          'renderTabBar',
          'children',
        ])
        expect(pages().map(page => page.props.feed)).toEqual([
          'feedgen|prod-whats-hot',
        ])
        expect(pages()[0].props.feedInfo).toBe(pinned[0])
      }
      const raw = Symbol('raw')
      const tabProps = {
        selectedPage: expectedIndex,
        extra: 'preserve',
        testID: 'override',
        [raw]: 42,
      }
      const header = mockPager.renderTabBar(tabProps)
      expect(header.key).toBe('FEEDS_TAB_BAR')
      expect(header.props.selectedPage).toBe(expectedIndex)
      expect(header.props.extra).toBe('preserve')
      expect(header.props[raw]).toBe(42)
      expect(header.props.testID).toBe('homeScreenFeedTabs')
      if (demo) {
        expect(header.props.feeds).toEqual([
          {displayName: 'Following', uri: 'following'},
          {displayName: 'Discover', uri: 'discover'},
        ])
      } else {
        expect(header.props.feeds).toBe(pinned)
      }
    },
  )

  test('preserves adjacent presses, selection ordering, native reset and right-nav synchronization', () => {
    render(mockCreateElement(Component, input(feeds)), {wrapper: Wrapper})
    const selected = mockPager.onPageSelected
    const pressed = mockPager.onTabPressed
    const scroll = mockPager.onPageScrollStateChanged
    const tabBar = mockPager.renderTabBar
    mockTrace.length = 0
    act(() => mockPager.onTabPressed?.(2))
    expect(pages()[2].props.isPageAdjacent).toBe(true)
    expect(mockPager.onPageSelected).toBe(selected)
    expect(mockPager.onTabPressed).toBe(pressed)
    expect(mockPager.onPageScrollStateChanged).toBe(scroll)
    expect(mockPager.renderTabBar).toBe(tabBar)
    act(() => mockPager.onPageSelected(2))
    expect(stateActions()).toEqual([
      ['spring', 0, {...mockSpringConfig, overshootClamping: true}],
      ['header', true, 42],
      ['select', 'list|b'],
      [
        'metric',
        true,
        'home:feedDisplayed',
        {index: 2, feedType: 'list', feedUrl: 'list|b'},
      ],
    ])
    expect(pages()[2].props.isPageFocused).toBe(true)
    expect(pages()[0].props.isPageAdjacent).toBe(false)
    mockTrace.length = 0
    act(() => mockExternalSelect('feedgen|a'))
    expect(stateActions()).toEqual([['setPage', true, 1]])
    mockTrace.length = 0
    act(() => {
      mockPager.onPageScrollStateChanged?.('idle')
      mockPager.onPageScrollStateChanged?.('settling')
      mockPager.onPageScrollStateChanged?.('dragging')
    })
    expect(stateActions()).toEqual([
      ['spring', 0, {...mockSpringConfig, overshootClamping: true}],
      ['header', true, 42],
    ])
    const header = mockPager.renderTabBar({})
    const press = header.props.onPressSelected as () => void
    act(() => press())
    expect(stateActions().at(-1)).toEqual(['softReset'])
    // The non-reactive focus callback still observes the latest selected feed.
    mockTrace.length = 0
    mockFocusCallbacks.at(-1)?.()
    expect(stateActions()).toEqual([
      [
        'metric',
        true,
        'home:feedDisplayed',
        {index: 1, feedType: 'feedgen', feedUrl: 'feedgen|a', reason: 'focus'},
      ],
    ])
  })

  test('preserves optimized feed-parameter identities across independent preference changes', () => {
    const renderProps = (preferences: ReturnType<typeof prefs>) =>
      mockCreateElement(Component, input(feeds, preferences))
    const result = render(renderProps(prefs(undefined)), {wrapper: Wrapper})
    const first = pages()[0].props.feedParams
    expect(first).toEqual({mergeFeedEnabled: false, mergeFeedSources: []})
    result.rerender(renderProps(prefs(undefined)))
    expect(pages()[0].props.feedParams).toBe(first)
    result.rerender(renderProps(prefs(false)))
    const disabled = pages()[0].props.feedParams
    expect(disabled).not.toBe(first)
    expect(disabled).toEqual(first)
    result.rerender(renderProps(prefs(true)))
    const enabled = pages()[0].props.feedParams
    expect(enabled).toEqual({
      mergeFeedEnabled: true,
      mergeFeedSources: ['a', 'b'],
    })
    result.rerender(renderProps(prefs(true)))
    expect(pages()[0].props.feedParams).toBe(enabled)
    result.rerender(renderProps(prefs(true, [...saved])))
    expect(pages()[0].props.feedParams).not.toBe(enabled)
    expect(pages()[0].props.feedParams).toEqual(enabled)
    result.rerender(renderProps(prefs(false)))
    expect(pages()[0].props.feedParams).not.toBe(disabled)
    expect(pages()[0].props.feedParams).toEqual(disabled)
  })
  test('preserves absent out-of-range selection and blur cleanup', () => {
    mockInitialSelection = 'feedgen|a'
    const result = render(mockCreateElement(Component, input(feeds)), {
      wrapper: Wrapper,
    })
    mockTrace.length = 0
    act(() => mockPager.onPageSelected(99))
    expect(stateActions()).toEqual([
      ['spring', 0, {...mockSpringConfig, overshootClamping: true}],
      ['header', true, 42],
      ['select', undefined],
      ['setPage', true, 0],
    ])
    expect(pages()[0].props.isPageFocused).toBe(true)
    mockTrace.length = 0
    result.unmount()
    expect(stateActions()).toEqual([
      ['spring', 0, {...mockSpringConfig, overshootClamping: true}],
      ['header', true, 42],
    ])
  })
})
