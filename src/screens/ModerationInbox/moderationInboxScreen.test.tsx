import {createElement, type ReactNode} from 'react'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {
  createAwaitBranchGuard,
  createAwaitFinallyGuard,
  createSelectedAwaitGuard,
} from '../../../packages/bindings/src/NativeControlNative'
import {ModerationInboxScreen as Port} from './ModerationInboxScreen'

type Query = {
  data?: unknown
  isLoading: boolean
  error?: unknown
  isFetchingNextPage: boolean
  hasNextPage: boolean
  refetch: () => Promise<unknown>
  fetchNextPage: () => Promise<unknown>
}
type ListProps = {
  data: unknown[]
  keyExtractor: (item: unknown) => string
  renderItem: (props: {item: unknown}) => ReactNode
  refreshing: boolean
  ListHeaderComponent?: ReactNode
  ListEmptyComponent?: ReactNode
  ListFooterComponent: ReactNode
  onRefresh: () => void
  onEndReached: () => void
  contentContainerStyle?: unknown
}
type PagerProps = {
  initialPage: number
  onPageSelected: (index: number) => void
  renderTabBar: (props: object) => ReactNode
  children: ReactNode
  ref?: {current: unknown}
}
const mockEvents: unknown[] = []
const mockQueries: Record<string, Query> = {}
const mockLists: ListProps[] = []
let mockPager: PagerProps
let mockTabBar: object
let mockRoute: object = {params: {}}
let mockFocused = true
const mockSetPage = (n: number) => mockEvents.push(['page', n])
const mockNav = {
  replaceParams: (p: unknown) => mockEvents.push(['replace', p]),
  setParams: (p: unknown) => mockEvents.push(['set', p]),
}
const mockAx = {
  metric: (name: string, props: unknown) => mockEvents.push([name, props]),
}
const mockMark = {mutate: (p: unknown) => mockEvents.push(['mark', p])}
const mockInvalidate = () => {
  mockEvents.push('invalidate')
  return Promise.resolve()
}
const mockTheme = {
  atoms: {
    text: {color: '#000'},
    border_contrast_low: {borderColor: '#bbb'},
    text_contrast_medium: {color: '#333'},
  },
}
const mockTabSymbol = Symbol('tab-prop')
const mockClickSymbol = Symbol('click-prop')
let mockStatusProps: {onAutoOpen?: () => void} | undefined
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/logger', () => ({
  logger: {
    error: (name: string, meta: unknown) => mockEvents.push([name, meta]),
  },
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (error: unknown) => String(error),
}))
jest.mock('@react-navigation/native', () => ({
  useFocusEffect: (effect: () => void) =>
    jest.requireActual<typeof import('react')>('react').useEffect(() => {
      effect()
    }, [effect]),
  useNavigation: () => mockNav,
  useRoute: () => mockRoute,
  useIsFocused: () => mockFocused,
}))
jest.mock('#/state/queries/moderationInboxQueries', () => ({
  useModerationInboxReportsQuery: (f: unknown) => {
    mockEvents.push(['reports', f])
    return mockQueries.reports
  },
  useModerationInboxActionedSubjectsQuery: (f: unknown) => {
    mockEvents.push(['subjects', f])
    return mockQueries.subjects
  },
  useModerationInboxUnreadCountQuery: () => mockQueries.unread,
  useModerationInboxAccountStatusQuery: () => mockQueries.status,
  useModerationInboxCacheMutation: () => mockInvalidate,
  useUpdateModerationInboxSeenMutation: () => mockMark,
}))
jest.mock('#/components/Layout', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Screen: View,
    Center: View,
    Header: {
      Outer: View,
      BackButton: View,
      Content: View,
      TitleText: Text,
      Slot: View,
    },
  }
})
jest.mock('#/components/Button', () => ({
  ButtonIcon:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/icons/SvgIconInbox', () => ({
  Inbox_Stroke2_Corner2_Rounded_Large: () => null,
}))
jest.mock('#/components/icons/SvgIconSettings', () => ({
  SettingsGear2_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/view/com/pager/Pager', () => ({
  Pager: (p: PagerProps) => {
    mockPager = p
    if (p.ref) p.ref.current = {setPage: mockSetPage}
    const R = jest.requireActual<typeof import('react')>('react'),
      {View} = jest.requireActual<typeof import('react-native')>('react-native')
    return R.createElement(
      View,
      null,
      p.renderTabBar({unread: ['override'], [mockTabSymbol]: 'symbol'}),
      p.children,
    )
  },
}))
jest.mock('#/view/com/pager/TabBar', () => ({
  TabBar: (p: object) => {
    mockTabBar = p
    return null
  },
}))
jest.mock('#/view/com/util/List', () => ({
  List: (p: ListProps) => {
    mockLists.push(p)
    const R = jest.requireActual<typeof import('react')>('react'),
      {View} = jest.requireActual<typeof import('react-native')>('react-native')
    return R.createElement(
      View,
      null,
      p.ListHeaderComponent,
      p.data.map(item =>
        R.createElement(
          View,
          {key: p.keyExtractor(item)},
          p.renderItem({item}),
        ),
      ),
      p.ListEmptyComponent,
      p.ListFooterComponent,
    )
  },
}))
jest.mock('#/view/com/util/EmptyState', () => {
  const mockComponentAlias = (p: {message: string}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        null,
        p.message,
      )
  return {EmptyState: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/components/Loader', () => ({
  Loader:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/Lists', () => ({
  ListFooter:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/Link', () => ({
  createStaticClick: (f: () => void) => ({
    onPress: f,
    [mockClickSymbol]: 'symbol',
  }),
  Link: jest.requireActual<typeof import('react-native')>('react-native').View,
  SimpleInlineLinkText: (p: {
    label: string
    children: ReactNode
    onPress: () => void
  }) => {
    mockEvents.push([
      'click-symbol',
      Object.getOwnPropertySymbols(p).map(s => Reflect.get(p, s) as unknown),
    ])
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native')
          .Pressable,
        {accessibilityLabel: p.label, onPress: p.onPress},
        p.children,
      )
  },
}))
jest.mock('./components/FilterMenu', () => {
  const FilterMenu = (p: {tab: string; setFilter: (f: string) => void}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native')
          .Pressable,
        {testID: p.tab, onPress: () => p.setFilter('pending')},
      )
  return {FilterMenu, make: FilterMenu}
})
jest.mock('./components/AccountStatus', () => {
  const AccountStatus = (p: {onAutoOpen?: () => void}) => {
    mockStatusProps = p
    mockEvents.push(['status', p])
    return null
  }
  return {AccountStatus, make: AccountStatus}
})
jest.mock('./components/YourReportRow', () => {
  const YourReportRow = (p: object) => {
    mockEvents.push(['report', p])
    return null
  }
  return {YourReportRow, make: YourReportRow}
})
jest.mock('./components/YourAccountRow', () => {
  const YourAccountRow = (p: object) => {
    mockEvents.push(['subject', p])
    return null
  }
  return {YourAccountRow, make: YourAccountRow}
})
function query(name: string, changes: Partial<Query> = {}): Query {
  return {
    isLoading: false,
    isFetchingNextPage: false,
    hasNextPage: true,
    refetch: () => {
      mockEvents.push(['refetch', name])
      return Promise.resolve()
    },
    fetchNextPage: () => {
      mockEvents.push(['next', name])
      return Promise.resolve()
    },
    ...changes,
  }
}
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (local = locales[0]) =>
  function LocalWrapper({children}: {children: ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
function normalize(value: unknown): unknown {
  if (typeof value === 'function') return '[callback]'
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(value).map(k => [k, normalize(Reflect.get(value, k))]),
    )
  return value
}
function init() {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  mockEvents.length = 0
  mockLists.length = 0
  mockRoute = {params: {}}
  mockFocused = true
  mockStatusProps = undefined
  mockQueries.reports = query('reports')
  mockQueries.subjects = query('subjects')
  mockQueries.unread = query('unread')
  mockQueries.status = query('status')
}
beforeEach(init)
function capture(Component: typeof Port, local = locales[0]) {
  mockEvents.length = 0
  mockLists.length = 0
  const r = render(createElement(Component), {wrapper: wrapper(local)})
  const result = {
    tree: normalize(r.toJSON()),
    events: normalize(mockEvents),
    pager: mockPager.initialPage,
    tabBar: normalize(mockTabBar),
    keys: mockLists.map(l => l.data.map(l.keyExtractor)),
    headers: mockLists.map(l => !!l.ListHeaderComponent),
    empty: mockLists.map(l => !!l.ListEmptyComponent),
  }
  r.unmount()
  return result
}
it('preserves pager routing, list header/empty states, and full-width fallback keys', () => {
  const reports = [{id: 4294967297}, {id: 1.5}]
  const subjects = [
    {subject: {did: 'did:plc:a'}, isRead: false},
    {subject: {uri: 'at://did:plc:a/a/b'}, isRead: true},
    {
      subject: {convoId: 'c'},
      src: 'service',
      createdAt: 'date',
      latestAction: {id: 4294967297},
    },
    {subject: {convoId: 'd'}, src: 'service', createdAt: 'date'},
  ]
  for (const local of locales)
    for (const route of [
      {},
      {tab: 'account'},
      {tab: 'reports', status: 'open'},
    ])
      for (const loading of [false, true])
        for (const data of [undefined, null, [], reports])
          for (const focused of [true]) {
            mockRoute = {params: route}
            mockFocused = focused
            mockQueries.reports = query('reports', {
              data:
                data === null
                  ? null
                  : data === undefined
                    ? undefined
                    : {pages: [{reports: data}]},
              isLoading: loading,
            })
            mockQueries.subjects = query('subjects', {
              data:
                data === null
                  ? null
                  : data === undefined
                    ? undefined
                    : {pages: [{subjects: data.length ? subjects : []}]},
              isLoading: loading,
            })
            mockQueries.unread = query('unread', {
              data: {
                unreadCounts: {
                  reports: 4294967297,
                  subjects: 4294967297,
                  accountStatus: -1,
                },
              },
            })
            mockQueries.status = query('status', {
              data: {
                standing: 'warning',
                enforcement: {state: 'none'},
                hasActiveStrikes: true,
              },
            })
            const result = capture(Port, local)
            expect(result.pager).toBe(
              route.tab === 'account' || route.status === 'open' ? 1 : 0,
            )
            expect(result.headers[0]).toBe(
              !loading && (data === undefined || Boolean(data?.length)),
            )
            expect(result.empty[0]).toBe(
              loading || data === null || data?.length === 0,
            )
            expect(result.keys[0]).toEqual(
              data?.length ? ['4294967297', '1.5'] : [],
            )
            expect(result.keys[1]).toEqual(
              data?.length
                ? [
                    'did:plc:a',
                    'at://did:plc:a/a/b',
                    'service:4294967297',
                    'service:date',
                  ]
                : [],
            )
            expect(result.tabBar).toMatchObject({
              unread: ['override'],
              align: 'left',
            })
          }
})
it('preserves navigation, filter, mark-read and raw rejection side effects', async () => {
  async function scenario(Component: typeof Port, reject: boolean) {
    init()
    mockRoute = {params: {status: 'open'}}
    mockQueries.reports = query('reports', {
      data: {pages: [{reports: [{id: 1}]}]},
      refetch: () => {
        mockEvents.push('reports-refresh')
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- deliberately exercise raw native rejection
        return reject ? Promise.reject('raw') : Promise.resolve()
      },
    })
    mockQueries.subjects = query('subjects', {
      data: {
        pages: [{subjects: [{subject: {did: 'did:plc:a'}, isRead: false}]}],
      },
      fetchNextPage: () => {
        mockEvents.push('subjects-next')
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- deliberately exercise raw native rejection
        return reject ? Promise.reject('raw-next') : Promise.resolve()
      },
    })
    mockQueries.status = query('status', {data: {standing: 'good'}})
    mockQueries.unread = query('unread', {
      data: {unreadCounts: {reports: 1, subjects: 1}},
    })
    const r = render(createElement(Component), {wrapper: wrapper()})
    act(() => {
      mockPager.onPageSelected(0)
      mockPager.onPageSelected(1)
      mockStatusProps?.onAutoOpen?.()
    })
    mockRoute = {params: {tab: 'reports'}}
    r.rerender(createElement(Component))
    fireEvent.press(r.getByTestId('reports'))
    fireEvent.press(r.getByTestId('account'))
    fireEvent.press(r.getByLabelText('Mark all reports as read'))
    fireEvent.press(r.getByLabelText('Mark all actions as read'))
    const last = mockLists.slice(-2)
    await act(async () => {
      for (const l of last) {
        l.onRefresh()
        l.onEndReached()
      }
      await Promise.resolve()
      await Promise.resolve()
    })
    expect(mockEvents).toContainEqual(['reports', 'pending'])
    expect(mockEvents).toContainEqual(['subjects', 'pending'])
    const out = normalize(
      mockEvents.filter(
        event =>
          !Array.isArray(event) ||
          ![
            'reports',
            'subjects',
            'status',
            'report',
            'subject',
            'click-symbol',
          ].includes(String(event[0])),
      ),
    )
    r.unmount()
    return out
  }
  for (const reject of [true, false]) {
    const events = await scenario(Port, reject)
    expect(events).toEqual(
      expect.arrayContaining([
        ['replace', {tab: 'reports'}],
        ['set', {tab: 'account'}],
        ['replace', {tab: 'account'}],
        ['mark', {sections: ['reports']}],
        ['mark', {sections: ['subjects', 'accountStatus']}],
        'reports-refresh',
        'invalidate',
        'subjects-next',
      ]),
    )
    if (reject)
      expect(events).toEqual(
        expect.arrayContaining([
          ['Failed to refresh moderation inbox reports', {error: 'raw'}],
          ['Failed to load more moderation inbox actions', {error: 'raw-next'}],
        ]),
      )
  }
})

it('preserves one-await settlement, rejection identity and finally on a throwing error handler', async () => {
  const reason = Symbol('reason'),
    handlerError = Symbol('handler'),
    events: unknown[] = []
  const run = createAwaitFinallyGuard(
    () => {
      events.push('before')
    },
    () => {
      events.push('start')
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify the original arbitrary value
      return Promise.reject(reason)
    },
    e => {
      events.push(e)
      // oxlint-disable-next-line typescript/only-throw-error -- verify cleanup despite a raw thrown value
      throw handlerError
    },
    () => {
      events.push('finally')
    },
  )
  const pending = run()
  expect(events).toEqual(['before', 'start'])
  await Promise.resolve()
  expect(events).toEqual(['before', 'start', reason, 'finally'])
  await expect(pending).rejects.toBe(handlerError)
  const selected = createSelectedAwaitGuard((enabled: boolean) =>
    enabled
      ? {
          start: () => {
            events.push('selected')
            return Promise.resolve(7)
          },
          onSuccess: () => {
            events.push('success')
          },
          onFailure: e => {
            events.push(e)
          },
        }
      : undefined,
  )
  await selected(false)
  expect(events).not.toContain('selected')
  const next = selected(true)
  expect(events.at(-1)).toBe('selected')
  await Promise.resolve()
  expect(events.at(-1)).toBe('success')
  await next
})

it('runs an explicitly selected post-catch action only after handling the await', async () => {
  const events: string[] = []
  const reason = new Error('start')
  const handlerError = new Error('handler')
  const select = (mode: 'success' | 'failure' | 'unhandled') => ({
    start: () =>
      mode === 'success' ? Promise.resolve() : Promise.reject(reason),
    onSuccess: () => {
      events.push('success')
    },
    onFailure: (error: unknown) => {
      expect(error).toBe(reason)
      events.push('failure')
      if (mode === 'unhandled') throw handlerError
    },
    get after() {
      events.push('read after')
      return () => {
        events.push('after')
      }
    },
  })
  await createSelectedAwaitGuard(select)('success')
  expect(events).toEqual(['success'])
  events.length = 0
  const run = createSelectedAwaitGuard(select, true)
  const pending = run('success')
  expect(events).toEqual([])
  await Promise.resolve()
  expect(events).toEqual(['success', 'read after', 'after'])
  await pending
  events.length = 0
  await run('failure')
  expect(events).toEqual(['failure', 'read after', 'after'])
  events.length = 0
  await expect(run('unhandled')).rejects.toBe(handlerError)
  expect(events).toEqual(['failure'])
})

it('forwards a native await without catching and consumes a handled value inside the catch', async () => {
  const events: unknown[] = []
  const reason = new Error('native rejection')
  const run = createAwaitBranchGuard<boolean, boolean, number>(
    (forward: boolean, fail: boolean) => {
      events.push('select')
      if (forward)
        return {
          kind: 'forward',
          run: () => (fail ? Promise.reject(reason) : Promise.resolve()),
        }
      return {
        kind: 'handled',
        run: () => (fail ? Promise.reject(reason) : Promise.resolve(7)),
        onSuccess: value => {
          events.push(value)
        },
        onFailure: error => {
          events.push(error)
        },
      }
    },
  )
  const success = run(false, false)
  expect(events).toEqual(['select'])
  await Promise.resolve()
  expect(events).toEqual(['select', 7])
  await success
  await run(false, true)
  expect(events.at(-1)).toBe(reason)
  await expect(run(true, true)).rejects.toBe(reason)
  expect(events.at(-1)).toBe('select')
})
