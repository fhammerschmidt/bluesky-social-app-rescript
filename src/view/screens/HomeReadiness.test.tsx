import {
  type ComponentProps,
  createElement as mockCreateElement,
  type ReactElement,
} from 'react'
import {View as MockView} from 'react-native'
import {render} from '@testing-library/react-native'

import {HomeScreen} from './Home'

let mockWeb = false
let mockNative = true
let mockPrefs: object | undefined
let mockFeeds: object[] | undefined
let mockLoading = false
let mockAccount: object | undefined
let mockReadyElement: ReactElement<Record<string, unknown>> | undefined
const mockTrace: string[] = []
const mockActions: unknown[][] = []
const mockScreens: Record<string, unknown>[] = []
const mockCenters: Record<string, unknown>[] = []
const mockShowLoggedOut = (value: boolean) =>
  mockActions.push(['splash', value])

jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/state/shell/loggedOutState', () => ({
  useLoggedOutViewControls: () => ({setShowLoggedOut: mockShowLoggedOut}),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({
    get data() {
      mockTrace.push('preferences.data')
      return mockPrefs
    },
  }),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({
    get currentAccount() {
      mockTrace.push('session.currentAccount')
      return mockAccount
    },
  }),
}))
jest.mock('#/state/queries/feedQueries', () => ({
  usePinnedFeedsInfos: () => ({
    get data() {
      mockTrace.push('pinned.data')
      return mockFeeds
    },
    get isLoading() {
      mockTrace.push('pinned.isLoading')
      return mockLoading
    },
  }),
}))
jest.mock('#/components/Layout', () => ({
  Screen: (props: {children?: ReactElement; testID?: string}) => {
    mockScreens.push(props)
    return mockCreateElement(MockView, {testID: props.testID}, props.children)
  },
  Center: (props: {children?: ReactElement; style?: unknown}) => {
    mockCenters.push(props)
    return mockCreateElement(
      MockView,
      {testID: 'loading-center'},
      props.children,
    )
  },
}))
jest.mock('#/view/com/util/MainScrollProvider', () => {
  const mockComponent = (props: {
    children: ReactElement<Record<string, unknown>>
  }) => {
    mockReadyElement = props.children
    return mockCreateElement(MockView, {testID: 'ready-provider'})
  }
  return {
    HomeHeaderModeProvider: mockComponent,
    HeaderModeProvider$make: mockComponent,
    useHomeHeaderMode: jest.fn(),
  }
})
// These are direct imports of the not-yet-mounted ready component.
jest.mock('#/view/com/feeds/FeedPage', () => ({FeedPage: jest.fn()}))
jest.mock('#/view/com/home/HomeHeader', () => {
  const component = jest.fn()
  return {HomeHeader: component, make: component}
})
jest.mock('#/view/com/pager/Pager', () => ({Pager: jest.fn()}))
jest.mock('#/view/com/posts/CustomFeedEmptyState', () => {
  const Component = jest.fn()
  return {CustomFeedEmptyState: Component, make: Component}
})
jest.mock('#/view/com/posts/FollowingEmptyState', () => {
  const Component = jest.fn()
  return {FollowingEmptyState: Component, make: Component}
})
jest.mock('#/view/com/posts/FollowingEndOfFeed', () => ({
  FollowingEndOfFeed: jest.fn(),
}))
jest.mock('#/screens/Home/NoFeedsPinned', () => ({NoFeedsPinned: jest.fn()}))
jest.mock('#/lib/hooks/useOTAUpdates', () => ({useOTAUpdates: jest.fn()}))
jest.mock('#/lib/hooks/useSetTitle', () => ({useSetTitle: jest.fn()}))
jest.mock('#/lib/hooks/useNonReactiveCallback', () => ({
  useNonReactiveCallback: jest.fn(),
}))
jest.mock('#/lib/notifications/notifications', () => ({
  useRequestNotificationsPermission: jest.fn(),
}))
jest.mock('#/state/shell/selectedFeed', () => ({
  useSelectedFeed: jest.fn(),
  useSetSelectedFeed: jest.fn(),
}))
jest.mock('#/state/events', () => ({emitSoftReset: jest.fn()}))
jest.mock('#/analytics', () => ({useAnalytics: jest.fn()}))
jest.mock('#/storage/hooks/demoMode', () => ({useDemoMode: jest.fn()}))
jest.mock('#/lib/constants', () => ({
  DISCOVER_FEED_URI: 'discover',
  PROD_DEFAULT_FEED: () => 'hot',
  TIMELINE_SAVED_FEED: {value: 'following'},
}))

const originalLocation = Object.getOwnPropertyDescriptor(window, 'location')
function location(search: string) {
  Object.defineProperty(window, 'location', {
    configurable: true,
    value: {search},
  })
}
type Props = ComponentProps<typeof HomeScreen>
const rawRoute = (name = 'Home', params?: object) => ({name, params})
const navigation = {
  navigate(this: unknown, ...args: unknown[]) {
    mockActions.push(['navigate', this === navigation, ...args])
  },
}
const props = (name?: string, params?: object) =>
  ({
    route: rawRoute(name, params),
    navigation,
    extra: 'preserve',
    preferences: 'overridden',
    pinnedFeedInfos: 'overridden',
  }) as unknown as Props
const readReady = () => mockReadyElement

beforeEach(() => {
  mockWeb = false
  mockNative = true
  mockPrefs = {savedFeeds: []}
  mockFeeds = []
  mockLoading = false
  mockAccount = undefined
  mockReadyElement = undefined
  mockTrace.length = 0
  mockActions.length = 0
  mockScreens.length = 0
  mockCenters.length = 0
  location('')
})
afterEach(() => {
  if (originalLocation)
    Object.defineProperty(window, 'location', originalLocation)
  else Reflect.deleteProperty(window, 'location')
})

describe('Home readiness', () => {
  const Component = HomeScreen
  const cases = [false, true].flatMap(native =>
    [false, true].flatMap(hasPrefs =>
      [false, true].flatMap(hasFeeds =>
        [false, true].map(loading => ({native, hasPrefs, hasFeeds, loading})),
      ),
    ),
  )
  test.each(cases)(
    'renders the exact readiness branch $native $hasPrefs $hasFeeds $loading',
    ({native, hasPrefs, hasFeeds, loading}) => {
      mockNative = native
      mockWeb = !native
      mockPrefs = hasPrefs ? {savedFeeds: []} : undefined
      mockFeeds = hasFeeds ? [] : undefined
      mockLoading = loading
      const input = props()
      const result = render(mockCreateElement(Component, input))
      expect(mockTrace).toEqual([
        'preferences.data',
        'session.currentAccount',
        'pinned.data',
        'pinned.isLoading',
      ])
      if (hasPrefs && hasFeeds && !loading) {
        expect(result.getByTestId('HomeScreen')).toBeTruthy()
        expect(result.getByTestId('ready-provider')).toBeTruthy()
        expect(mockScreens.at(-1)?.noInsetTop).toBe(native)
        expect(readReady()?.props).toMatchObject({
          route: input.route,
          navigation,
          extra: 'preserve',
          preferences: mockPrefs,
          pinnedFeedInfos: mockFeeds,
        })
        expect(readReady()?.props.preferences).toBe(mockPrefs)
        expect(readReady()?.props.pinnedFeedInfos).toBe(mockFeeds)
        expect(readReady()?.props.route).toBe(input.route)
        expect(readReady()?.props.navigation).toBe(navigation)
      } else {
        expect(result.getByTestId('loading-center')).toBeTruthy()
        expect(result.queryByTestId('HomeScreen')).toBeNull()
        expect(mockCenters.at(-1)?.style).toEqual({
          height: '100%',
          alignContent: 'center',
          justifyContent: 'center',
          paddingBottom: 100,
        })
      }
      expect(mockActions).toEqual([])
    },
  )

  test.each([
    [
      true,
      false,
      '?splash=true',
      'Start',
      {name: 'name', rkey: 'key'},
      [['splash', true]],
    ],
    [true, false, '?splash=TRUE', 'Start', {name: 'name', rkey: 'key'}, []],
    [
      true,
      true,
      '?splash=true',
      'Start',
      {name: 'name', rkey: 'key'},
      [['navigate', true, 'StarterPack', {name: 'name', rkey: 'key'}]],
    ],
    [false, false, '?splash=true', 'Start', {name: 'name', rkey: 'key'}, []],
    [
      false,
      true,
      '',
      'Start',
      {name: 'name', rkey: 'key'},
      [['navigate', true, 'StarterPack', {name: 'name', rkey: 'key'}]],
    ],
    [false, true, '', 'Start', {name: '', rkey: 'key'}, []],
    [false, true, '', 'Start', {name: 'name', rkey: ''}, []],
    [false, true, '', 'Start', undefined, []],
    [false, true, '', 'Home', {name: 'name', rkey: 'key'}, []],
  ] as const)(
    'preserves splash and starter-pack route effects %s %s %s %s',
    (web, session, search, route, params, actions) => {
      mockWeb = web
      mockNative = !web
      mockAccount = session ? {did: 'did:plc:a'} : undefined
      location(search)
      // Effects still run while the screen waits for its real data.
      mockLoading = true
      const input = props(route, params)
      const result = render(mockCreateElement(Component, input))
      expect(mockActions).toEqual(actions)
      result.rerender(mockCreateElement(Component, input))
      expect(mockActions).toEqual(actions)
    },
  )
  test('preserves ordered starter-pack getter reads and route changes', () => {
    mockAccount = {did: 'did:plc:a'}
    const reads: string[] = []
    const params = {
      get name() {
        reads.push('name')
        return 'starter'
      },
      get rkey() {
        reads.push('rkey')
        return 'record'
      },
    }
    const result = render(mockCreateElement(Component, props('Start', params)))
    expect(reads).toEqual(['name', 'rkey', 'rkey', 'name'])
    expect(mockActions).toEqual([
      ['navigate', true, 'StarterPack', {name: 'starter', rkey: 'record'}],
    ])
    result.rerender(mockCreateElement(Component, props('Home', params)))
    expect(mockActions).toHaveLength(1)
    result.rerender(
      mockCreateElement(Component, props('Start', {name: 'next', rkey: 'new'})),
    )
    expect(mockActions.at(-1)).toEqual([
      'navigate',
      true,
      'StarterPack',
      {name: 'next', rkey: 'new'},
    ])
    expect(mockActions).toHaveLength(2)
  })

  test('moves between waiting and ready with the current query values', () => {
    const input = props()
    mockLoading = true
    const result = render(mockCreateElement(Component, input))
    expect(result.getByTestId('loading-center')).toBeTruthy()
    mockLoading = false
    mockFeeds = [{uri: 'feed'}]
    result.rerender(mockCreateElement(Component, input))
    expect(result.getByTestId('ready-provider')).toBeTruthy()
    expect(readReady()?.props.pinnedFeedInfos).toBe(mockFeeds)
    mockPrefs = undefined
    result.rerender(mockCreateElement(Component, input))
    expect(result.getByTestId('loading-center')).toBeTruthy()
  })
})
