import {createElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render, waitFor} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type app} from '#/lexicons'
import {StarterPackCard} from './OnboardingStarterPackCard'

const cid = 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
const indexedAt = '2026-01-02T03:04:05.000Z'
const owner = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'owner.test',
} satisfies app.bsky.actor.defs.ProfileViewBasic
const list = {
  uri: `at://${owner.did}/app.bsky.graph.list/list`,
  cid,
  name: 'Current list',
  purpose: 'app.bsky.graph.defs#referencelist',
  listItemCount: 12,
} satisfies app.bsky.graph.defs.ListViewBasic
type Profile = app.bsky.actor.defs.ProfileView
const self: Profile = {
  did: 'did:plc:abcdefghijklmnopqrstuv01',
  handle: 'self.test',
}
const good: Profile = {
  did: 'did:plc:abcdefghijklmnopqrstuv02',
  handle: 'good.test',
}
const other: Profile = {
  did: 'did:plc:abcdefghijklmnopqrstuv03',
  handle: 'other.test',
}
const ignored: Profile = {
  did: 'did:plc:pifkcjimdcfwaxkanzhwxufp',
  handle: 'ignored.test',
}
const memberProfiles: Profile[] = [
  self,
  good,
  ignored,
  {
    did: 'did:plc:abcdefghijklmnopqrstuv04',
    handle: 'blocked.test',
    viewer: {blockedBy: true},
  },
  {
    did: 'did:plc:abcdefghijklmnopqrstuv05',
    handle: 'blocking.test',
    viewer: {blocking: `at://${self.did}/app.bsky.graph.block/1`},
  },
  {
    did: 'did:plc:abcdefghijklmnopqrstuv06',
    handle: 'muted.test',
    viewer: {muted: true},
  },
  {
    did: 'did:plc:abcdefghijklmnopqrstuv07',
    handle: 'mutedlist.test',
    viewer: {mutedByList: list},
  },
  {
    did: 'did:plc:abcdefghijklmnopqrstuv08',
    handle: 'following.test',
    viewer: {following: `at://${self.did}/app.bsky.graph.follow/1`},
  },
  other,
  good,
]
const members: app.bsky.graph.defs.ListItemView[] = memberProfiles.map(
  (subject, i) => ({
    uri: `at://${owner.did}/app.bsky.graph.listitem/i${i}`,
    subject,
  }),
)
const pack: app.bsky.graph.defs.StarterPackView = {
  $type: 'app.bsky.graph.defs#starterPackView',
  cid,
  indexedAt,
  creator: owner,
  uri: `at://${owner.did}/app.bsky.graph.starterpack/current`,
  list,
  listItemsSample: members,
  joinedAllTimeCount: 30,
  record: {
    $type: 'app.bsky.graph.starterpack',
    name: 'Current pack',
    description: 'Example description',
    list: list.uri,
    createdAt: indexedAt,
  },
}
let mockGtPhone = false
let mockFailures = 'success'
const mockEvents: unknown[] = []
const mockReason = Symbol('raw failure')
const mockPds = {}
const mockAppview = {}
const mockQuery = {}
let mockResolveMembers: (value: typeof members) => void
let mockResolveWrites: (uris: Map<string, string>) => void
let mockRejectMembers: (reason: unknown) => void
let mockRejectWrites: (reason: unknown) => void
let mockOnVisible: () => void

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useBreakpoints: () => ({gtPhone: mockGtPhone}),
  useTheme: () => ({
    atoms: {
      border_contrast_medium: {borderColor: '#ddd'},
      text_contrast_medium: {color: '#333'},
    },
  }),
  web: (style: unknown) => style,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: self}),
  usePdsClient: () => mockPds,
  useAppviewClient: () => mockAppview,
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('#/state/queries/listMembersQueries', () => ({
  getAllListMembers: (client: unknown, uri: string) => {
    mockEvents.push(['members', client === mockAppview, uri])
    return new Promise((resolve, reject) => {
      mockResolveMembers = resolve
      mockRejectMembers = reject
    })
  },
}))
jest.mock('#/screens/Onboarding/onboardingFollow', () => ({
  bulkWriteFollows: (
    pds: unknown,
    app: unknown,
    dids: string[],
    via: unknown,
  ) => {
    mockEvents.push(['writes', pds === mockPds, app === mockAppview, dids, via])
    return new Promise((resolve, reject) => {
      mockResolveWrites = resolve
      mockRejectWrites = reject
    })
  },
}))
jest.mock('#/state/cache/profileShadow', () => ({
  updateProfileShadow: (qc: unknown, did: string, value: unknown) =>
    mockEvents.push(['shadow', qc === mockQuery, did, value]),
}))
jest.mock('#/lib/batchedUpdates', () => ({
  batchedUpdates: (run: () => void) => {
    mockEvents.push(['batch:start'])
    run()
    mockEvents.push(['batch:end'])
  },
}))
jest.mock('#/screens/Onboarding/OnboardingLayout', () => ({
  useOnboardingScrollViewVisibility: (_ref: unknown, onVisible: () => void) => {
    mockOnVisible = onVisible
    return onVisible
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
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/icons/SvgIconCheck', () => ({
  Check_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/screens/Search/components/SearchStarterPackCard', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const AvatarStack = (props: object) =>
    R.createElement(View, {...props, testID: 'avatars'})
  return {AvatarStack, Avatars$make: AvatarStack}
})
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text, Pressable, View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    ButtonIcon: (props: object) =>
      R.createElement(View, {...props, testID: 'icon'}),
    Button: ({
      label,
      onPress,
      children,
      disabled,
      ...props
    }: {
      label: string
      onPress: () => unknown
      children: ReactNode
      disabled: boolean
    }) =>
      R.createElement(
        Pressable,
        {
          ...props,
          accessibilityLabel: label,
          disabled,
          onPress,
          testID: 'follow-all',
        },
        children,
      ),
  }
})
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
  mockGtPhone = scenario === 'wide'
  mockFailures = scenario
  const view =
    scenario === 'invalid'
      ? {...pack, record: {}}
      : scenario === 'no-list'
        ? {...pack, list: undefined}
        : scenario === 'no-sample'
          ? {...pack, listItemsSample: undefined}
          : pack
  const recId = scenario === 'legacy' ? undefined : 'rec-1'
  const wrapper = (id: string | undefined, position: number) =>
    createElement(
      I18nProvider,
      {i18n: locale},
      createElement(StarterPackCard, {view, recId: id, position}),
    )
  const r = render(wrapper(recId, 2))
  const snapshots: unknown[] = [normalize(r.toJSON())]
  act(() => {
    mockOnVisible()
    mockOnVisible()
  })
  if (scenario === 'visibility') {
    r.rerender(wrapper('rec-2', 3))
    act(() => {
      mockOnVisible()
      mockOnVisible()
    })
  }
  if (scenario !== 'invalid') {
    fireEvent.press(r.getByTestId('follow-all'))
    snapshots.push(normalize(r.toJSON()))
    if (scenario !== 'no-list') {
      expect(mockEvents.some(e => Array.isArray(e) && e[0] === 'members')).toBe(
        true,
      )
      if (mockFailures === 'members-error') {
        act(() => mockRejectMembers(mockReason))
      } else {
        act(() => mockResolveMembers(members))
        await waitFor(() =>
          expect(
            mockEvents.some(e => Array.isArray(e) && e[0] === 'writes'),
          ).toBe(true),
        )
        if (mockFailures === 'writes-error')
          act(() => mockRejectWrites(mockReason))
        else act(() => mockResolveWrites(new Map([[good.did, 'follow:good']])))
      }
      await waitFor(() =>
        expect(mockEvents.some(e => Array.isArray(e) && e[0] === 'toast')).toBe(
          true,
        ),
      )
      snapshots.push(normalize(r.toJSON()))
    }
  }
  r.unmount()
  return {snapshots, events: normalize(mockEvents)}
}

test('follow all preserves duplicate eligible DIDs, native batches, raw following values and telemetry', async () => {
  const {snapshots, events} = await capture(locales[0], 'success')
  const goodResult = {followingUri: 'follow:good'}
  expect(events).toEqual([
    [
      'metric',
      'starterPack:suggestion:seen',
      {
        logContext: 'Onboarding',
        starterPack: pack.uri,
        recId: 'rec-1',
        position: 2,
      },
    ],
    ['members', true, list.uri],
    [
      'writes',
      true,
      true,
      [good.did, other.did, good.did],
      {uri: pack.uri, cid},
    ],
    ['batch:start'],
    ['shadow', true, good.did, goodResult],
    ['shadow', true, other.did, {followingUri: undefined}],
    ['shadow', true, good.did, goodResult],
    ['batch:end'],
    ['toast', 'All accounts have been followed!', {type: 'success'}],
    [
      'metric',
      'starterPack:followAll',
      {
        logContext: 'Onboarding',
        starterPack: pack.uri,
        count: 3,
        recId: 'rec-1',
        position: 2,
      },
    ],
  ])
  expect(JSON.stringify(snapshots[0])).toContain('"numPending":8')
  expect(JSON.stringify(snapshots[1])).toContain('"disabled":true')
  expect(JSON.stringify(snapshots[2])).toContain('"disabled":true')
})
test.each(['members-error', 'writes-error'])(
  'failed follow preserves raw rejection and no success updates: %s',
  async scenario => {
    const {events, snapshots} = await capture(locales[0], scenario)
    expect(events).toContainEqual([
      'toast',
      'An error occurred while trying to follow all',
      {type: 'error'},
    ])
    expect(events).toContainEqual([
      'log',
      scenario === 'members-error'
        ? 'Failed to get list members for Starter Pack'
        : 'Failed to follow all accounts',
      {safeMessage: mockReason},
    ])
    expect(events).not.toContainEqual(['batch:start'])
    expect(JSON.stringify(snapshots[2])).toContain('"disabled":false')
  },
)
test('visibility metric is deduplicated per recommendation key and updates on replacement', async () => {
  const {events} = await capture(locales[1], 'visibility')
  expect(
    (events as unknown[][]).filter(
      e => e[0] === 'metric' && e[1] === 'starterPack:suggestion:seen',
    ),
  ).toEqual([
    [
      'metric',
      'starterPack:suggestion:seen',
      {
        logContext: 'Onboarding',
        starterPack: pack.uri,
        recId: 'rec-1',
        position: 2,
      },
    ],
    [
      'metric',
      'starterPack:suggestion:seen',
      {
        logContext: 'Onboarding',
        starterPack: pack.uri,
        recId: 'rec-2',
        position: 3,
      },
    ],
  ])
})
test('no list does not start member query, invalid record does not render', async () => {
  const noList = await capture(locales[0], 'no-list')
  expect((noList.events as unknown[][]).some(e => e[0] === 'members')).toBe(
    false,
  )
  const invalid = await capture(locales[0], 'invalid')
  expect(invalid.snapshots).toEqual([null])
})
