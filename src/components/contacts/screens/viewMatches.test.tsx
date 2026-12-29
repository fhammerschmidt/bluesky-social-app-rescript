import {createElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, fireEvent, render, waitFor} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type Action, type State} from '../contactsFlowState'
import {ViewMatches} from './ViewMatches'

const mockEvents: unknown[] = []
let mockFailure: unknown
let mockDismissFailure: unknown
const mockTheme = {
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
}
const mockPds = {}
const mockAppview = {
  call: (...args: unknown[]) => {
    mockEvents.push(['call', ...args])
    if (mockDismissFailure) return mockReject(mockDismissFailure)
    return Promise.resolve({})
  },
}
function mockReject(reason: unknown): Promise<never> {
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejections
  return Promise.reject(reason)
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  useGutters: (value: unknown) => ({gutters: value}),
  tokens: {space: {md: 8}},
}))
jest.mock('#/state/session', () => ({
  useAppviewClient: () => mockAppview,
  usePdsClient: () => mockPds,
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => null,
}))
jest.mock('#/state/cache/profileShadow', () => ({
  updateProfileShadow: (_client: unknown, did: string, value: unknown) =>
    mockEvents.push(['shadow', did, value]),
}))
jest.mock('#/state/queries/findContactsQueries', () => ({
  useMatchesPassthroughQuery: (matches: unknown) => matches,
  optimisticRemoveMatch: (_client: unknown, did: string) =>
    mockEvents.push(['remove', did]),
}))
jest.mock('#/lib/async/wait', () => ({
  wait: (ms: number, promise: Promise<unknown>) => {
    mockEvents.push(['wait', ms])
    return promise
  },
}))
jest.mock('#/screens/Onboarding/onboardingFollow', () => ({
  bulkWriteFollows: (pds: unknown, app: unknown, dids: string[]) => {
    mockEvents.push(['bulk', pds === mockPds, app === mockAppview, dids])
    if (mockFailure) return mockReject(mockFailure)
    return Promise.resolve(new Map([[dids[0], 'follow:one']]))
  },
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
  }),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockEvents.push(['log', ...args])},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/lib/strings/errors', () => ({
  isNetworkError: (reason: unknown) => reason === 'network',
  cleanError: (reason: unknown) => String(reason),
}))
jest.mock('#/lexicons', () => ({
  app: {bsky: {contact: {dismissMatch: 'dismiss'}}},
}))
jest.mock('#/components/Layout', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {Header: {Outer: View, BackButton: View, Content: View, Slot: View}}
})
jest.mock('#/screens/Onboarding/OnboardingLayout', () => ({
  OnboardingPosition: () => null,
}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text, Pressable} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    ButtonIcon: () => null,
    Button: ({
      label,
      onPress,
      children,
      disabled,
      size,
    }: {
      label: string
      onPress: () => unknown
      children: ReactNode
      disabled?: boolean
      size: string
    }) =>
      R.createElement(
        Pressable,
        {
          accessibilityLabel: label,
          disabled,
          onPress,
          testID: 'button-' + size,
        },
        children,
      ),
  }
})
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/icons/SvgIconCheck', () => ({
  Check_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/forms/SearchInput', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {TextInput, Pressable, View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    SearchInput: ({onClearText, ...props}: {onClearText: () => void}) =>
      R.createElement(
        View,
        {},
        R.createElement(TextInput, {...props, testID: 'search'}),
        R.createElement(Pressable, {testID: 'clear', onPress: onClearText}),
      ),
  }
})
jest.mock('#/components/Lists', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const ListFooter = (props: object) =>
    R.createElement(View, {...props, testID: 'footer'})
  return {ListFooter, Footer$make: ListFooter}
})
jest.mock('../components/InviteInfo', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const InviteInfo = (props: object) =>
    R.createElement(View, {...props, testID: 'invite-info'})
  return {InviteInfo, make: InviteInfo}
})
jest.mock('./ContactsMatchItem', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View, Pressable, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const MatchItem = ({
    profile,
    onFollow,
    onRemoveSuggestion,
  }: {
    profile: {did: string}
    onFollow: () => void
    onRemoveSuggestion: (did: string) => void
  }) =>
    R.createElement(
      View,
      {},
      R.createElement(Text, {}, profile.did),
      R.createElement(Pressable, {
        testID: 'follow-' + profile.did,
        onPress: onFollow,
      }),
      R.createElement(Pressable, {
        testID: 'dismiss-' + profile.did,
        onPress: () => onRemoveSuggestion(profile.did),
      }),
    )
  return {MatchItem, make: MatchItem}
})
jest.mock('./ContactsContactItem', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const ContactItem = ({contact}: {contact: {id: string}}) =>
    R.createElement(Text, {}, contact.id)
  return {ContactItem, make: ContactItem}
})
jest.mock('./ContactMatchesPresentation', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Header = ({
    titleText,
    subtitleText,
    children,
    ...rest
  }: {
    titleText: ReactNode
    subtitleText?: ReactNode
    children?: ReactNode
  }) =>
    R.createElement(
      View,
      rest,
      R.createElement(Text, {}, titleText),
      subtitleText ? R.createElement(Text, {}, subtitleText) : null,
      children,
    )
  const SearchEmptyState = ({query}: {query: string}) =>
    R.createElement(Text, {}, 'empty search ' + query)
  const TotallyEmptyState = () => R.createElement(Text, {}, 'empty all')
  return {
    Header,
    HeaderComponent$make: Header,
    SearchEmptyState,
    SearchEmptyStateComponent$make: SearchEmptyState,
    TotallyEmptyState,
    TotallyEmptyStateComponent$make: TotallyEmptyState,
  }
})
jest.mock('#/view/com/util/List', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    List: ({
      ref,
      data,
      renderItem,
      keyExtractor,
      ListFooterComponent,
    }: {
      ref: React.Ref<unknown>
      data: unknown[]
      renderItem: (p: {item: unknown}) => ReactNode
      keyExtractor: (item: unknown) => string
      ListFooterComponent?: ReactNode
    }) => {
      R.useImperativeHandle(ref, () => ({
        scrollToOffset: (options: unknown) =>
          mockEvents.push(['scroll', options]),
      }))
      return R.createElement(
        View,
        {testID: 'list'},
        ...data.map(item =>
          R.createElement(
            View,
            {key: keyExtractor(item), testID: 'key-' + keyExtractor(item)},
            renderItem({item}),
          ),
        ),
        ListFooterComponent,
      )
    },
  }
})
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({bottom: 4}),
}))

const profile = (id: string, name: string, handle: string) => ({
  did: id,
  displayName: name,
  handle,
})
const state = {
  step: '4: view matches',
  matches: [
    {profile: profile('one', 'Alice', 'alice.example')},
    {profile: profile('two', 'Béatrice', 'bea.example')},
    {profile: profile('three', 'Charlie', 'charlie.example')},
  ],
  contacts: [
    {id: 'a', firstName: 'Albert', lastName: 'Zed', name: 'ignored'},
    {id: 'b', firstName: null, lastName: 'Béatrice', name: 'alias'},
  ],
  dismissedMatches: ['three'],
} as Extract<State, {step: '4: view matches'}>
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
function normalize(value: unknown): unknown {
  if (typeof value === 'function') return 'function'
  if (Array.isArray(value)) return value.map(normalize)
  if (value !== null && typeof value === 'object')
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, normalize(v)]),
    )
  return value
}
async function capture(locale: (typeof locales)[number], scenario: string) {
  mockEvents.length = 0
  mockFailure = scenario === 'follow-error' ? 'failure' : undefined
  mockDismissFailure =
    scenario === 'dismiss-network'
      ? 'network'
      : scenario === 'dismiss-error'
        ? Symbol.for('failure')
        : undefined
  const input =
    scenario === 'empty'
      ? {...state, contacts: [], matches: []}
      : scenario === 'no-matches'
        ? {...state, matches: []}
        : state
  const context = scenario === 'standalone' ? 'Standalone' : 'Onboarding'
  const query = new QueryClient({defaultOptions: {mutations: {retry: false}}})
  const dispatch = (action: Action) => {
    mockEvents.push(['dispatch', action])
  }
  const r = render(
    createElement(
      I18nProvider,
      {i18n: locale},
      createElement(
        QueryClientProvider,
        {client: query},
        createElement(ViewMatches, {
          state: input,
          dispatch,
          context,
          onNext: () => {
            mockEvents.push(['next'])
          },
        }),
      ),
    ),
  )
  const snapshots: unknown[] = [normalize(r.toJSON())]
  if (scenario === 'search') {
    fireEvent(r.getByTestId('search'), 'focus')
    snapshots.push(normalize(r.toJSON()))
    fireEvent.changeText(r.getByTestId('search'), 'béa')
    snapshots.push(normalize(r.toJSON()))
    fireEvent.changeText(r.getByTestId('search'), 'alias')
    snapshots.push(normalize(r.toJSON()))
    fireEvent.press(r.getByTestId('clear'))
    fireEvent(r.getByTestId('search'), 'blur')
    snapshots.push(normalize(r.toJSON()))
  }
  if (scenario.startsWith('follow-')) {
    fireEvent.press(r.getByTestId('follow-one'))
    act(() => {
      fireEvent.press(r.getByTestId('button-small'), {
        nativeEvent: {synthetic: true},
      })
    })
    await waitFor(() =>
      expect(mockEvents.some(e => Array.isArray(e) && e[0] === 'toast')).toBe(
        true,
      ),
    )
    snapshots.push(normalize(r.toJSON()))
  }
  if (scenario.startsWith('dismiss-')) {
    act(() => {
      fireEvent.press(r.getByTestId('dismiss-one'))
    })
    await waitFor(() =>
      expect(
        mockEvents.some(
          e => Array.isArray(e) && (e[0] === 'remove' || e[0] === 'toast'),
        ),
      ).toBe(true),
    )
  }
  fireEvent.press(r.getByTestId('button-large'))
  r.unmount()
  query.clear()
  return {snapshots, events: normalize(mockEvents)}
}

test('search respects match names and contact first/last names, and scrolls on focus, edits and blur', async () => {
  const {snapshots, events} = await capture(locales[0], 'search')
  const texts = snapshots.map(value => JSON.stringify(value))
  expect(texts[0]).toContain('key-one')
  expect(texts[0]).toContain('key-two')
  expect(texts[0]).not.toContain('key-three')
  expect(texts[0]).toContain('key-matches header')
  expect(texts[0]).toContain('key-contacts header')
  expect(texts[1]).not.toContain('key-matches header')
  expect(texts[2]).toContain('key-two')
  expect(texts[2]).toContain('key-b')
  expect(texts[2]).not.toContain('key-one')
  expect(texts[3]).toContain('key-search empty state')
  expect(texts[4]).toContain('key-matches header')
  expect(events).toEqual([
    ...Array.from({length: 4}, () => ['scroll', {offset: 0, animated: false}]),
    [
      'metric',
      'onboarding:contacts:nextPressed',
      {matchCount: 3, followCount: 0, dismissedMatchCount: 1},
    ],
    ['next'],
  ])
})

test.each(['follow-ok', 'follow-error'])(
  'follow-all preserves cache changes and cumulative count: %s',
  async scenario => {
    const {events} = await capture(locales[0], scenario)
    expect(events).toEqual([
      ['metric', 'contacts:matches:follow', {entryPoint: 'Onboarding'}],
      [
        'metric',
        'contacts:matches:followAll',
        {followCount: 2, entryPoint: 'Onboarding'},
      ],
      ['shadow', 'one', {followingUri: 'pending'}],
      ['shadow', 'two', {followingUri: 'pending'}],
      ['bulk', true, true, ['one', 'two']],
      ['wait', 500],
      ...(scenario === 'follow-ok'
        ? [
            ['shadow', 'one', {followingUri: 'follow:one'}],
            ['shadow', 'two', {followingUri: undefined}],
            ['toast', 'All friends followed!', {type: 'success'}],
          ]
        : [
            [
              'toast',
              'Failed to follow all your friends, please try again',
              {type: 'error'},
            ],
            ['shadow', 'one', {followingUri: undefined}],
            ['shadow', 'two', {followingUri: undefined}],
          ]),
      [
        'metric',
        'onboarding:contacts:nextPressed',
        {
          matchCount: 3,
          followCount: scenario === 'follow-ok' ? 3 : 1,
          dismissedMatchCount: 1,
        },
      ],
      ['next'],
    ])
  },
)
test.each(['dismiss-ok', 'dismiss-network', 'dismiss-error'])(
  'dismiss preserves optimistic removal, rollback and raw rejection: %s',
  async scenario => {
    const {events} = await capture(locales[0], scenario)
    expect(events).toEqual([
      ['metric', 'contacts:matches:dismiss', {entryPoint: 'Onboarding'}],
      ['dispatch', {type: 'DISMISS_MATCH', payload: {did: 'one'}}],
      ['call', 'dismiss', {subject: 'one'}],
      ...(scenario === 'dismiss-ok'
        ? [['remove', 'one']]
        : [
            ['dispatch', {type: 'DISMISS_MATCH_FAILED', payload: {did: 'one'}}],
            ...(scenario === 'dismiss-network'
              ? [
                  [
                    'toast',
                    'Failed to hide suggestion, please check your internet connection',
                    {type: 'error'},
                  ],
                ]
              : [
                  [
                    'log',
                    'Dismissing match failed',
                    {safeMessage: Symbol.for('failure')},
                  ],
                  [
                    'toast',
                    'An error occurred while hiding suggestion. Symbol(failure)',
                    {type: 'error'},
                  ],
                ]),
          ]),
      [
        'metric',
        'onboarding:contacts:nextPressed',
        {matchCount: 3, followCount: 0, dismissedMatchCount: 1},
      ],
      ['next'],
    ])
  },
)
test('standalone navigation does not emit onboarding metrics', async () => {
  expect((await capture(locales[1], 'standalone')).events).toEqual([['next']])
})
