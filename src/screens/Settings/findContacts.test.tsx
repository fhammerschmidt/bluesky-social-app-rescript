import {createElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {app} from '#/lexicons'
import {FindContactsSettingsScreen} from './FindContactsSettings'
const mockEvents: unknown[] = []
const mockAccount = {did: 'did:plc:self'}
const mockProfiles = [
  {did: 'did:plc:one', viewer: {}},
  {did: 'did:plc:blocked', viewer: {blocking: 'blocked'}},
  {did: 'did:plc:muted', viewer: {muted: true}},
  {did: 'did:plc:followed', viewer: {following: 'followed'}},
  {did: 'did:plc:self', viewer: {}},
  {did: 'did:plc:two', viewer: {}},
]
const mockStatus = {syncedAt: '2026-01-01T00:00:00.000Z', matchesCount: 6}
let mockStatusData: unknown = {syncStatus: mockStatus}
let mockStatusError: unknown
let mockMatches: unknown = {
  pages: [
    {matches: mockProfiles.slice(0, 3)},
    {matches: mockProfiles.slice(3)},
  ],
}
let mockNative = true,
  mockFocused = true,
  mockAvailable = true,
  mockPending = false,
  mockNextPage = true,
  mockFetchingNextPage = false,
  mockModeration: unknown = {}
let mockFailure: unknown
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: '#333'},
    border_contrast_high: {borderColor: '#aaa'},
  },
}
const mockControl = {
  id: 'invite',
  open: () => mockEvents.push('invite'),
  close: () => {},
}
const mockQueryKey = ['find-contacts', 'sync-status']
const mockPds = {name: 'mockPds'}
const mockClient = {
  call: (method: unknown, params: unknown) => {
    mockEvents.push(['call', method, params])
    if (mockFailure) {
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw rejection values
      return Promise.reject(mockFailure)
    }
    if (method === app.bsky.contact.getMatches)
      return Promise.resolve(
        (params as {cursor?: string}).cursor
          ? {matches: mockProfiles.slice(3)}
          : {cursor: 'next', matches: mockProfiles.slice(0, 3)},
      )
    return Promise.resolve(undefined)
  },
}
let mockListProps:
  | {
      data: typeof mockProfiles
      onRefresh: () => void
      onEndReached: () => void
      refreshing: boolean
    }
  | undefined
let mockProfileShadow: (typeof mockProfiles)[number] | undefined
let mockFinishStatus: () => void = () => {},
  mockFinishMatches: () => void = () => {}
let mockDeferredRefetch = false
function mockRefetch(which: string) {
  mockEvents.push(['refetch', which])
  return mockDeferredRefetch
    ? new Promise<void>(resolve => {
        if (which === 'status') mockFinishStatus = resolve
        else mockFinishMatches = resolve
      })
    : Promise.resolve()
}
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  usePdsClient: () => mockPds,
  useAppviewClient: () => mockClient,
}))
jest.mock('#/state/queries/findContactsQueries', () => ({
  get getMatches() {
    return jest.requireActual<typeof import('#/lexicons')>('#/lexicons').app
      .bsky.contact.getMatches
  },
  get findContactsStatusQueryKey() {
    return mockQueryKey
  },
  useContactsSyncStatusQuery: () => ({
    data: mockStatusData,
    error: mockStatusError,
    refetch: () => mockRefetch('status'),
  }),
  useContactsMatchesQuery: () => ({
    data: mockMatches,
    isPending: mockPending,
    hasNextPage: mockNextPage,
    isFetchingNextPage: mockFetchingNextPage,
    refetch: () => mockRefetch('matches'),
    fetchNextPage: () => {
      mockEvents.push('next')
      return Promise.resolve()
    },
  }),
  optimisticRemoveMatch: (_client: unknown, did: string) =>
    mockEvents.push(['optimistic', did]),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (profile: (typeof mockProfiles)[number]) =>
    mockProfileShadow ?? profile,
  updateProfileShadow: (_client: unknown, did: string, update: unknown) =>
    mockEvents.push(['shadow', did, update]),
}))
jest.mock('#/screens/Onboarding/onboardingFollow', () => ({
  bulkWriteFollows: (pds: unknown, appview: unknown, dids: string[]) => {
    mockEvents.push(['bulk', pds === mockPds, appview === mockClient, dids])
    return Promise.resolve(new Map([['did:plc:one', 'synthetic-uri']]))
  },
}))
jest.mock('#/lib/async/wait', () => ({
  wait: (ms: number, p: Promise<unknown>) => {
    mockEvents.push(['wait', ms])
    return p
  },
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (error: unknown) => String(error),
  isNetworkError: (error: unknown) => error === 'network',
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockEvents.push(['log', ...args])},
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
  }),
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('@react-navigation/native', () => ({useIsFocused: () => mockFocused}))
jest.mock('expo-contacts/legacy', () => ({
  isAvailableAsync: () => Promise.resolve(mockAvailable),
}))
jest.mock('#/lib/constants', () => ({
  HITSLOP_10: {top: 10, left: 10, bottom: 10, right: 10},
  urls: {
    website: {blog: {findFriendsAnnouncement: 'https://example.test/contacts'}},
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  tokens: {borderRadius: {lg: 12}},
  useTheme: () => mockTheme,
  useGutters: () => ({padding: 12}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    ButtonIcon: () => null,
    Button: (p: {
      label: string
      children: ReactNode
      onPress: () => void
      disabled?: boolean
    }) =>
      R.createElement(
        Pressable,
        {
          accessibilityRole: 'button',
          accessibilityLabel: p.label,
          onPress: p.onPress,
          disabled: p.disabled,
        },
        p.children,
      ),
  }
})
jest.mock('#/components/contacts/components/HeroImage', () => {
  const Component = () => null
  return {ContactsHeroImage: Component, make: Component}
})
jest.mock('#/features/inviteFriends', () => ({InviteFriendsDialog: () => null}))
jest.mock('#/features/inviteFriends/InviteFriendsDialog', () => {
  const Component = () => null
  return {InviteFriendsDialog: Component, make: Component}
})
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/icons/SvgIconArrowRotate', () => ({
  ArrowRotateClockwise_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTrash', () => ({
  Trash_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Layout', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Screen: View,
    Content: View,
    Header: {
      Outer: View,
      BackButton: () => null,
      Content: View,
      Slot: () => null,
      TitleText: Text,
    },
  }
})
jest.mock('#/components/Link', () => {
  const {Text, View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {InlineLinkText: Text, Link: View}
})
jest.mock('#/components/ProfileCardMain', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Header: View,
    Avatar: () => null,
    NameAndHandle: (p: {profile: {did: string}}) =>
      R.createElement(Text, null, p.profile.did),
    FollowButton: (p: {profile: {did: string}; onFollow: () => void}) =>
      R.createElement(Pressable, {
        testID: 'follow-' + p.profile.did,
        onPress: p.onFollow,
      }),
  }
})
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/view/com/util/error/LegacyErrorScreen', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  const mockComponentAlias = (p: {
    title: string
    message: string
    onPressTryAgain?: () => void
  }) =>
    R.createElement(
      Pressable,
      {testID: 'status-error', onPress: p.onPressTryAgain},
      R.createElement(Text, null, p.title, p.message),
    )
  return {
    ErrorScreen: mockComponentAlias,
    make: mockComponentAlias,
  }
})
jest.mock('#/view/com/util/List', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View} = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    List: (
      p: NonNullable<typeof mockListProps> & {
        renderItem: (p: {
          item: (typeof mockProfiles)[number]
          index: number
        }) => ReactNode
        ListHeaderComponent: ReactNode
        ListFooterComponent: ReactNode
      },
    ) => {
      mockListProps = p
      return R.createElement(
        View,
        null,
        p.ListHeaderComponent,
        ...p.data.map((item, index) =>
          R.createElement(
            R.Fragment,
            {key: item.did},
            p.renderItem({item, index}),
          ),
        ),
        p.ListFooterComponent,
      )
    },
  }
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (client: QueryClient, local = locales[0]) =>
  function LocalWrapper({children}: {children: ReactNode}) {
    return (
      <QueryClientProvider client={client}>
        <I18nProvider i18n={local}>{children}</I18nProvider>
      </QueryClientProvider>
    )
  }
function normalize(value: unknown): unknown {
  if (value === app.bsky.contact.getMatches) return 'getMatches'
  if (value === app.bsky.contact.dismissMatch) return 'dismissMatch'
  if (value === app.bsky.contact.removeData) return 'removeData'
  if (value instanceof Error) return {name: value.name, message: value.message}
  if (typeof value === 'function') return '[callback]'
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, normalize(v)]),
    )
  return value
}
async function settle() {
  await act(async () => {
    await new Promise(resolve => setTimeout(resolve, 30))
  })
}
function reset() {
  mockEvents.length = 0
  mockStatusData = {syncStatus: mockStatus}
  mockStatusError = undefined
  mockMatches = {
    pages: [
      {matches: mockProfiles.slice(0, 3)},
      {matches: mockProfiles.slice(3)},
    ],
  }
  mockNative = true
  mockFocused = true
  mockAvailable = true
  mockPending = false
  mockNextPage = true
  mockFetchingNextPage = false
  mockModeration = {}
  mockFailure = undefined
  mockListProps = undefined
  mockProfileShadow = undefined
  mockDeferredRefetch = false
}
it('preserves native/web status, nullish states, availability, presentation and invite actions', async () => {
  for (const local of locales)
    for (const scenario of [
      'web',
      'loading',
      'error',
      'intro',
      'intro-no',
      'null-sync',
      'status',
      'pending',
      'missing-pages',
      'unfocused',
      'no-moderation',
    ]) {
      const run = async () => {
        reset()
        mockNative = scenario !== 'web'
        mockFocused = scenario !== 'unfocused'
        mockAvailable = scenario !== 'intro-no'
        mockPending = scenario === 'pending'
        mockModeration = scenario === 'no-moderation' ? undefined : {}
        mockMatches = scenario === 'missing-pages' ? {} : mockMatches
        if (scenario === 'loading' || scenario === 'error')
          mockStatusData = undefined
        if (scenario === 'error') mockStatusError = new Error('Synthetic error')
        if (scenario === 'intro' || scenario === 'intro-no') mockStatusData = {}
        if (scenario === 'null-sync') mockStatusData = {syncStatus: null}
        const client = new QueryClient({
          defaultOptions: {queries: {retry: false}, mutations: {retry: false}},
        })
        const r = render(
          createElement(FindContactsSettingsScreen, {} as never),
          {wrapper: wrapper(client, local)},
        )
        await settle()
        if (scenario === 'error') fireEvent.press(r.getByTestId('status-error'))
        if (['intro', 'intro-no', 'null-sync'].includes(scenario))
          fireEvent.press(r.getByRole('button'))
        const result = {events: normalize(mockEvents)}
        r.unmount()
        client.clear()
        return result
      }
      const result = await run()
      if (scenario === 'error')
        expect(result.events).toContainEqual(['refetch', 'status'])
      if (['intro', 'intro-no', 'null-sync'].includes(scenario))
        expect(result.events).toContain('invite')
      if (['loading', 'error', 'unfocused'].includes(scenario))
        expect(result.events).not.toContainEqual([
          'metric',
          'contacts:settings:presented',
          expect.anything(),
        ])
      else
        expect(result.events).toContainEqual([
          'metric',
          'contacts:settings:presented',
          {
            hasPreviouslySynced: !['intro', 'intro-no', 'null-sync'].includes(
              scenario,
            ),
            matchCount: ['intro', 'intro-no', 'null-sync'].includes(scenario)
              ? undefined
              : 6,
          },
        ])
    }
})
it('preserves pagination, two pending refreshes, filtered follows and raw shadow/cache updates, dismiss and remove outcomes', async () => {
  for (const local of locales)
    for (const scenario of ['follow', 'dismiss', 'delete'])
      for (const failure of [
        undefined,
        'network',
        new Error('Synthetic failure'),
      ]) {
        const run = async () => {
          reset()
          mockFailure = failure
          const client = new QueryClient({
            defaultOptions: {
              queries: {retry: false},
              mutations: {retry: false},
            },
          })
          const r = render(
            createElement(FindContactsSettingsScreen, {} as never),
            {wrapper: wrapper(client, local)},
          )
          mockListProps?.onEndReached()
          mockDeferredRefetch = true
          act(() => mockListProps?.onRefresh())
          const pending = mockListProps?.refreshing
          await act(async () => {
            mockFinishStatus()
            await Promise.resolve()
          })
          const half = mockListProps?.refreshing
          await act(async () => {
            mockFinishMatches()
            await Promise.resolve()
          })
          const final = mockListProps?.refreshing
          mockDeferredRefetch = false
          if (scenario === 'follow')
            fireEvent.press(r.getAllByRole('button')[0])
          if (scenario === 'dismiss')
            fireEvent.press(r.getAllByRole('button')[1])
          if (scenario === 'delete')
            fireEvent.press(r.getAllByRole('button').at(-1)!)
          await settle()
          const result = {
            pending,
            half,
            final,
            events: normalize(mockEvents),
            cache: client.getQueryData(mockQueryKey),
          }
          r.unmount()
          client.clear()
          return result
        }
        const result = await run()
        expect([result.pending, result.half, result.final]).toEqual([
          true,
          true,
          false,
        ])
        expect(result.events).toContain('next')
        if (scenario === 'follow') {
          expect(result.events).toContainEqual([
            'call',
            'getMatches',
            {limit: 100, cursor: undefined},
          ])
          if (!failure) {
            expect(result.events).toContainEqual([
              'call',
              'getMatches',
              {limit: 100, cursor: 'next'},
            ])
            expect(result.events).toContainEqual([
              'bulk',
              true,
              true,
              ['did:plc:one', 'did:plc:two'],
            ])
            expect(result.events).toContainEqual(['wait', 500])
            expect(result.events).toContainEqual([
              'shadow',
              'did:plc:one',
              {followingUri: 'synthetic-uri'},
            ])
            expect(result.events).toContainEqual([
              'shadow',
              'did:plc:two',
              {followingUri: undefined},
            ])
          }
        } else if (scenario === 'dismiss') {
          expect(result.events).toContainEqual(['optimistic', 'did:plc:one'])
          expect(result.events).toContainEqual([
            'call',
            'dismissMatch',
            {subject: 'did:plc:one'},
          ])
        } else {
          expect(result.events).toContainEqual(['call', 'removeData', {}])
          if (!failure)
            expect(result.cache).toStrictEqual({syncStatus: undefined})
          else expect(result.cache).toBeUndefined()
        }
      }
})
