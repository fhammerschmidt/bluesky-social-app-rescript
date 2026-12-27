import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {StarterPackHeader} from './StarterPackHeader'

const cid = 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
const indexedAt = '2026-01-02T03:04:05.000Z'
const owner = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'owner.test',
} satisfies app.bsky.actor.defs.ProfileViewBasic
const routeParams = {name: owner.handle, rkey: 'current'}
const list = {
  uri: `at://${owner.did}/app.bsky.graph.list/list`,
  cid,
  name: 'Current list',
  purpose: 'app.bsky.graph.defs#referencelist',
} satisfies app.bsky.graph.defs.ListViewBasic
const pack: app.bsky.graph.defs.StarterPackView = {
  $type: 'app.bsky.graph.defs#starterPackView',
  cid,
  indexedAt,
  creator: owner,
  uri: `at://${owner.did}/app.bsky.graph.starterpack/current`,
  list,
  joinedAllTimeCount: 30,
  record: {
    $type: 'app.bsky.graph.starterpack',
    name: 'Current pack',
    description: 'Example description',
    list: list.uri,
    createdAt: indexedAt,
    descriptionFacets: [],
  },
}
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
const blocked: Profile = {
  did: 'did:plc:abcdefghijklmnopqrstuv04',
  handle: 'blocked.test',
  viewer: {blockedBy: true},
}
const blocking: Profile = {
  did: 'did:plc:abcdefghijklmnopqrstuv05',
  handle: 'blocking.test',
  viewer: {
    blocking: 'at://did:plc:abcdefghijklmnopqrstuv01/app.bsky.graph.block/1',
  },
}
const muted: Profile = {
  did: 'did:plc:abcdefghijklmnopqrstuv06',
  handle: 'muted.test',
  viewer: {muted: true},
}
const following: Profile = {
  did: 'did:plc:abcdefghijklmnopqrstuv07',
  handle: 'following.test',
  viewer: {
    following: 'at://did:plc:abcdefghijklmnopqrstuv01/app.bsky.graph.follow/1',
  },
}
const members: app.bsky.graph.defs.ListItemView[] = [
  self,
  good,
  blocked,
  blocking,
  muted,
  following,
  other,
  good,
].map((subject, i) => ({
  uri: `at://${owner.did}/app.bsky.graph.listitem/i${i}`,
  subject,
}))
function deferred<T>() {
  let resolve!: (value: T) => void
  let reject!: (error: unknown) => void
  const promise = new Promise<T>((res, rej) => {
    resolve = res
    reject = rej
  })
  return {promise, resolve, reject}
}
type Button = PropsWithChildren<{
  label: string
  onPress: () => unknown
  disabled?: boolean
}>
type Subpage = PropsWithChildren<{
  creator: object
  isOwner: boolean
  title: string
  href: string
  avatar: undefined
}>
let mockTrace: unknown[][]
let mockSession: boolean
let mockAccount: Profile | undefined
let mockGetThrow: unknown
let mockWriteThrow: unknown
let mockMembers: ReturnType<typeof deferred<typeof members>>
let mockWrites: ReturnType<typeof deferred<Map<string, string>>>
let mockListeners: Map<string, () => void>
const mockAppview = {client: 'appview'}
const mockPds = {client: 'pds'}
const mockQuery = {client: 'query'}
const mockMetric = jest.fn((...args: unknown[]) => {
  mockTrace.push(['metric', ...args])
})
const mockAnalytics = {metric: mockMetric}
const mockShare = jest.fn(() => {
  mockTrace.push(['share'])
})
const mockActive = jest.fn((arg: unknown) => {
  mockTrace.push(['active', arg])
})
const mockRequest = jest.fn((arg: unknown) => {
  mockTrace.push(['request', arg])
})
const mockCapture = jest.fn((...args: unknown[]) => {
  mockTrace.push(['capture', ...args])
})
const mockSubpage = jest.fn((_props: Subpage) => {})
const mockButtons = jest.fn((_props: Button) => {})
const mockRich = jest.fn(
  (_props: {value: {text: string; facets: unknown}}) => {},
)
const mockOverflow = jest.fn((_props: object) => {})
const mockGet = jest.fn((_client: object, _uri: string) => {
  mockTrace.push(['get'])
  // oxlint-disable-next-line typescript/only-throw-error -- deliberately exercise raw synchronous catch identity.
  if (mockGetThrow !== undefined) throw mockGetThrow
  return mockMembers.promise
})
const mockWrite = jest.fn(
  (_pds: object, _appview: object, _dids: string[], _ref: object) => {
    mockTrace.push(['write'])
    // oxlint-disable-next-line typescript/only-throw-error -- deliberately exercise raw synchronous catch identity.
    if (mockWriteThrow !== undefined) throw mockWriteThrow
    return mockWrites.promise
  },
)
const mockNav = {
  addListener: jest.fn((event: string, callback: () => void) => {
    mockListeners.set(event, callback)
    return () => {}
  }),
  removeListener: jest.fn((event: string, callback: () => void) => {
    expect(mockListeners.get(event) === callback).toBe(true)
    mockListeners.delete(event)
  }),
}
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockSession, currentAccount: mockAccount}),
  useAppviewClient: () => mockAppview,
  usePdsClient: () => mockPds,
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('@react-navigation/native', () => ({useNavigation: () => mockNav}))
jest.mock('#/state/shell/landing', () => ({
  useSetActiveStarterPack: () => mockActive,
}))
jest.mock('#/state/shell/loggedOutState', () => ({
  useLoggedOutViewControls: () => ({requestSwitchToAccount: mockRequest}),
}))
jest.mock('#/state/shell/progress-guide', () => ({
  useProgressGuideControls: () => ({captureAction: mockCapture}),
  ProgressGuideAction: {Follow: 'follow'},
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/state/queries/listMembersQueries', () => ({
  getAllListMembers: (client: object, uri: string) => mockGet(client, uri),
}))
jest.mock('#/screens/Onboarding/onboardingFollow', () => ({
  bulkWriteFollows: (
    pds: object,
    appview: object,
    dids: string[],
    ref: object,
  ) => mockWrite(pds, appview, dids, ref),
}))
jest.mock('#/state/cache/profileShadow', () => ({
  updateProfileShadow: (...args: unknown[]) => {
    mockTrace.push(['shadow', ...args])
  },
}))
jest.mock('#/lib/batchedUpdates', () => ({
  batchedUpdates: (fn: () => void) => {
    mockTrace.push(['batch:start'])
    fn()
    mockTrace.push(['batch:end'])
  },
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (...args: unknown[]) => {
      mockTrace.push(['log', ...args])
    },
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => {
    mockTrace.push(['toast', ...args])
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key: string) => ({atom: key})}),
  useTheme: () => ({atoms: {text_contrast_medium: {color: 'gray'}}}),
}))
jest.mock('#/view/com/profile/ProfileSubpageHeader', () => {
  const Header = (props: Subpage) => {
    'use no memo'
    mockSubpage(props)
    return <MockView>{props.children}</MockView>
  }
  return {ProfileSubpageHeader: Header, make: Header}
})
jest.mock('#/components/Button', () => ({
  Button: (props: Button) => {
    'use no memo'
    mockButtons(props)
    return <MockView>{props.children}</MockView>
  },
  ButtonText: MockText,
  ButtonIcon: () => null,
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/icons/SvgIconTrending', () => ({
  Trending3_Stroke2_Corner1_Rounded: () => null,
}))
jest.mock('#/components/RichText', () => ({
  RichText: (props: {value: {text: string; facets: unknown}}) => {
    'use no memo'
    mockRich(props)
    return null
  },
}))
jest.mock('./StarterPackOverflowMenu', () => ({
  make: (props: object) => {
    'use no memo'
    mockOverflow(props)
    return null
  },
}))
beforeEach(() => {
  jest.clearAllMocks()
  i18n.loadAndActivate({locale: 'en', messages: en})
  mockTrace = []
  mockSession = true
  mockAccount = self
  mockGetThrow = undefined
  mockWriteThrow = undefined
  mockMembers = deferred()
  mockWrites = deferred()
  mockListeners = new Map()
})
function mount(starterPack = pack) {
  return render(
    <I18nProvider i18n={i18n}>
      <StarterPackHeader
        starterPack={starterPack}
        routeParams={routeParams}
        onOpenShareDialog={mockShare}
      />
    </I18nProvider>,
  )
}
function button(label: string) {
  return mockButtons.mock.calls.filter(([p]) => p.label === label).at(-1)?.[0]
}
test('logged-out focus and removal callbacks, join order and exact cleanup identities', () => {
  mockSession = false
  mockAccount = undefined
  const ui = mount()
  expect(mockSubpage.mock.lastCall?.[0]).toMatchObject({
    title: 'Current pack',
    href: '/profile/owner.test',
    creator: owner,
    isOwner: false,
    avatar: undefined,
  })
  expect(mockRich.mock.lastCall?.[0].value.text).toBe('Example description')
  expect(mockOverflow).not.toHaveBeenCalled()
  mockListeners.get('focus')?.()
  mockListeners.get('beforeRemove')?.()
  button('Join Bluesky')?.onPress()
  expect(mockTrace).toEqual([
    ['active', {uri: pack.uri}],
    ['active', undefined],
    ['active', {uri: pack.uri}],
    ['request', {requestedAccount: 'new'}],
  ])
  const focus = mockListeners.get('focus'),
    before = mockListeners.get('beforeRemove')
  ui.unmount()
  expect(mockNav.removeListener.mock.calls).toEqual([
    ['focus', focus],
    ['beforeRemove', before],
  ])
  expect(mockListeners.size).toBe(0)
})
test('owner share preserves actual callback and no logged-out side effects', () => {
  mockAccount = owner
  mount()
  expect(mockSubpage.mock.lastCall?.[0].isOwner).toBe(true)
  expect(mockSubpage.mock.lastCall?.[0].creator === owner).toBe(true)
  expect(button('Follow all')).toBeUndefined()
  expect(button('Share this Starter Pack')?.onPress === mockShare).toBe(true)
  expect(mockOverflow.mock.lastCall?.[0]).toMatchObject({
    starterPack: pack,
    routeParams,
    onOpenShareDialog: mockShare,
  })
  mockListeners.get('focus')?.()
  mockListeners.get('beforeRemove')?.()
  expect(mockTrace).toEqual([])
})
test('follow all preserves filter order/duplicates, direct settlement and exact batched updates', async () => {
  mount()
  let action: unknown
  act(() => {
    action = button('Follow all')?.onPress()
  })
  expect(button('Follow all')?.disabled).toBe(true)
  expect(mockTrace).toEqual([['get']])
  expect(mockGet).toHaveBeenCalledWith(mockAppview, list.uri)
  await act(async () => {
    mockMembers.resolve(members)
    await Promise.resolve()
    expect(mockTrace).toEqual([['get'], ['write']])
  })
  const dids = [good.did, other.did, good.did]
  expect(mockWrite).toHaveBeenCalledWith(mockPds, mockAppview, dids, {
    uri: pack.uri,
    cid,
  })
  expect(mockTrace).toEqual([['get'], ['write']])
  const followUri =
    'at://did:plc:abcdefghijklmnopqrstuv01/app.bsky.graph.follow/1'
  await act(async () => {
    mockWrites.resolve(new Map([[good.did, followUri]]))
    await action
  })
  expect(button('Follow all')?.disabled).toBe(false)
  expect(mockTrace).toEqual([
    ['get'],
    ['write'],
    ['batch:start'],
    ['shadow', mockQuery, good.did, {followingUri: followUri}],
    ['shadow', mockQuery, other.did, {followingUri: undefined}],
    ['shadow', mockQuery, good.did, {followingUri: followUri}],
    ['batch:end'],
    ['toast', 'All accounts have been followed!'],
    ['capture', 'follow', 3],
    [
      'metric',
      'starterPack:followAll',
      {logContext: 'StarterPackProfilesList', starterPack: pack.uri, count: 3},
    ],
  ])
})
test('missing list is an immediate fulfilled no-op', async () => {
  mount({...pack, list: undefined})
  await act(async () => {
    await button('Follow all')?.onPress()
  })
  expect(mockTrace).toEqual([])
})
test('synchronous members error with adversarial exception-shaped object is not normalized', async () => {
  const raw = {RE_EXN_ID: 'JsExn', _1: Symbol('raw payload')}
  mockGetThrow = raw
  mount()
  let action: unknown
  act(() => {
    action = button('Follow all')?.onPress()
  })
  // The synchronous catch happens before the async function returns.
  expect(mockTrace).toEqual([
    ['get'],
    ['toast', 'An error occurred while trying to follow all', {type: 'error'}],
    ['log', 'Failed to get list members for Starter Pack', {safeMessage: raw}],
  ])
  await act(async () => {
    await action
  })
  expect(
    (mockTrace.at(-1)?.[2] as {safeMessage: object}).safeMessage === raw,
  ).toBe(true)
  expect(button('Follow all')?.disabled).toBe(false)
})
test('rejected members Promise passes raw Symbol by identity', async () => {
  const raw = Symbol('members')
  mount()
  let action: unknown
  act(() => {
    action = button('Follow all')?.onPress()
  })
  await act(async () => {
    mockMembers.reject(raw)
    await action
  })
  expect(mockTrace).toEqual([
    ['get'],
    ['toast', 'An error occurred while trying to follow all', {type: 'error'}],
    ['log', 'Failed to get list members for Starter Pack', {safeMessage: raw}],
  ])
  expect(mockWrite).not.toHaveBeenCalled()
})
test('synchronous write error preserves raw identity and skips successor effects', async () => {
  const raw = {
    get RE_EXN_ID(): never {
      throw new Error('must not inspect exception')
    },
  }
  mockWriteThrow = raw
  mount()
  let action: unknown
  act(() => {
    action = button('Follow all')?.onPress()
  })
  await act(async () => {
    mockMembers.resolve(members)
    await action
  })
  expect(mockTrace.map(entry => entry.slice(0, 2))).toEqual([
    ['get'],
    ['write'],
    ['toast', 'An error occurred while trying to follow all'],
    ['log', 'Failed to follow all accounts'],
  ])
  expect(
    (mockTrace.at(-1)?.[2] as {safeMessage: object}).safeMessage === raw,
  ).toBe(true)
  expect(button('Follow all')?.disabled).toBe(false)
})
test('rejected write Promise preserves reason and no batch/telemetry', async () => {
  const raw = Symbol('write')
  mount()
  let action: unknown
  act(() => {
    action = button('Follow all')?.onPress()
  })
  await act(async () => {
    mockMembers.resolve(members)
    await Promise.resolve()
  })
  await act(async () => {
    mockWrites.reject(raw)
    await action
  })
  expect(mockTrace).toEqual([
    ['get'],
    ['write'],
    ['toast', 'An error occurred while trying to follow all', {type: 'error'}],
    ['log', 'Failed to follow all accounts', {safeMessage: raw}],
  ])
})
test('wrong record type returns no header but still registers original lifecycle controls', () => {
  mount({
    ...pack,
    record: {$type: 'app.bsky.feed.post', text: 'not a starter pack'},
  })
  expect(mockSubpage).not.toHaveBeenCalled()
  expect(mockListeners.size).toBe(2)
})
test('localized joined count and in-place locale switch preserve visible message', () => {
  const ui = mount()
  expect(
    ui.getByText('30 people have joined Bluesky via this Starter Pack!'),
  ).toBeTruthy()
  act(() => i18n.loadAndActivate({locale: 'de', messages: de}))
  expect(
    ui.queryByText('30 people have joined Bluesky via this Starter Pack!'),
  ).toBeNull()
})
