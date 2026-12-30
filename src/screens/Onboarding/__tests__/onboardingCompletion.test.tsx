import {createElement} from 'react'
import {TID} from '@atproto/common-web'
import {act, render} from '@testing-library/react-native'

import {app as mockApp} from '#/lexicons'
import {StepFinished} from '../StepFinished'

const mockEvents: unknown[] = []
const mockReason = Symbol('raw failure')
const mockExtra = Symbol('raw extra property')
const mockBlob = {opaque: 'blob-first'}
const mockSecondBlob = {opaque: 'blob-second'}
const mockCid = 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
const mockUri =
  'at://did:plc:abcdefghijklmnopqrstuvwx/app.bsky.graph.starterpack/current'
const mockListUri =
  'at://did:plc:abcdefghijklmnopqrstuvwx/app.bsky.graph.list/list'
const mockFeedUri =
  'at://did:plc:abcdefghijklmnopqrstuvwx/app.bsky.feed.generator/pack-feed'
const mockPack = {
  uri: mockUri,
  cid: mockCid,
  creator: {did: 'did:plc:abcdefghijklmnopqrstuvwx'},
  list: {uri: mockListUri},
  feeds: [{uri: mockFeedUri}],
  record: {$type: 'app.bsky.graph.starterpack', name: 'Synthetic pack'},
}
const mockMembers = [
  {subject: {did: 'did:plc:first'}},
  {subject: {did: 'did:plc:second'}},
]
let mockScenario = ''
let mockActive: {uri: string} | undefined
type MockPack = Omit<typeof mockPack, 'record' | 'list' | 'feeds'> & {
  record: object
  list?: typeof mockPack.list
  feeds?: typeof mockPack.feeds
}
let mockCurrentPack: MockPack
let mockExisting: Record<PropertyKey, unknown> | null
let mockSeenProfile: unknown
let mockBlobReads = 0
let mockState: unknown
let mockFinish: () => Promise<void>
let mockSetSavingStates: boolean[]
let mockResolveBulk: () => void
const mockDefaultFeed = {
  type: 'feed',
  value: 'at://synthetic/discover',
  pinned: true,
  [mockExtra]: 12,
}
const mockTimeline = {
  type: 'timeline',
  value: 'following',
  pinned: true,
  [mockExtra]: 13,
}
const mockVideo = {
  type: 'feed',
  value: 'at://synthetic/video',
  pinned: true,
  [mockExtra]: 14,
}
function mockReject(reason: unknown): Promise<never> {
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw rejection identity
  return Promise.reject(reason)
}
function mockThrow(reason: unknown): never {
  // oxlint-disable-next-line typescript/only-throw-error -- verify raw native throw identity
  throw reason
}
const mockAppview = {
  call(method: unknown, params: unknown) {
    mockEvents.push([
      'pack',
      method === mockApp.bsky.graph.getStarterPack,
      params,
    ])
    if (mockScenario === 'pack-error') return mockReject(mockReason)
    if (mockScenario === 'pack-null-response') return Promise.resolve(null)
    if (mockScenario === 'pack-undefined-rejection')
      return mockReject(undefined)
    return Promise.resolve({starterPack: mockCurrentPack})
  },
}
const mockPds = {
  did: 'did:plc:me',
  call(method: unknown, params: unknown) {
    if (method === 'interests') {
      mockEvents.push(['interests', params])
      if (mockScenario === 'interests-error') return mockReject(mockReason)
      return Promise.resolve({})
    }
    if (method === 'feeds') {
      mockEvents.push(['feeds', params])
      if (mockScenario === 'feeds-error') return mockReject(mockReason)
      return Promise.resolve({})
    }
    if (method === 'profile') {
      mockEvents.push(['profile'])
      if (mockScenario === 'profile-error') return mockReject(mockReason)
      const update = params as (existing: unknown) => Promise<unknown>
      return update(mockExisting).then(next => {
        mockSeenProfile = next
        mockEvents.push(['profile-result', next === mockExisting, next])
        return {}
      })
    }
    throw Error('unexpected PDS method')
  },
}
const mockQuery = {
  invalidateQueries({queryKey}: {queryKey: string[]}) {
    mockEvents.push(['invalidate', queryKey])
    if (mockScenario === 'invalidate-throw') mockThrow(mockReason)
    if (mockScenario === 'invalidate-error' && queryKey[0] === 'prefs')
      return mockReject(mockReason)
    return Promise.resolve()
  },
}
const mockAx = {
  metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
}
const mockDispatch = (action: unknown) => mockEvents.push(['dispatch', action])
const mockOnboardDispatch = (action: unknown) =>
  mockEvents.push(['shell', action])
const mockSetActive = (value: unknown) => mockEvents.push(['active', value])
const mockSetChecked = (value: unknown) => mockEvents.push(['checked', value])
const mockStartGuide = (value: unknown) => mockEvents.push(['guide', value])
const mockPermission = (context: string) => {
  mockEvents.push(['permission', context])
  return mockScenario === 'permission-error'
    ? mockReject(mockReason)
    : Promise.resolve()
}
jest.mock('#/screens/Onboarding/state', () => ({
  useOnboardingInternalState: () => ({
    state: mockState,
    dispatch: mockDispatch,
  }),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/state/session', () => ({
  usePdsClient: () => mockPds,
  useAppviewClient: () => mockAppview,
}))
jest.mock('#/state/ShellState', () => ({
  useOnboardingDispatch: () => mockOnboardDispatch,
}))
jest.mock('#/state/shell/landing', () => ({
  useActiveStarterPack: () => mockActive,
  useSetActiveStarterPack: () => mockSetActive,
}))
jest.mock('#/state/preferences/UsedStarterPacks', () => ({
  useSetHasCheckedForStarterPack: () => mockSetChecked,
}))
jest.mock('#/state/shell/progressGuide', () => ({
  useProgressGuideControls: () => ({startProgressGuide: mockStartGuide}),
}))
jest.mock('#/lib/notifications/notifications', () => ({
  useRequestNotificationsPermission: () => mockPermission,
}))
jest.mock('#/logger', () => ({
  logger: {
    info: (...args: unknown[]) => mockEvents.push(['info', ...args]),
    error: (...args: unknown[]) => mockEvents.push(['error', ...args]),
  },
}))
jest.mock('#/lib/constants', () => ({
  BSKY_APP_ACCOUNT_DID: 'did:plc:bsky',
  get DISCOVER_SAVED_FEED() {
    return mockDefaultFeed
  },
  get TIMELINE_SAVED_FEED() {
    return mockTimeline
  },
  get VIDEO_SAVED_FEED() {
    return mockVideo
  },
}))
jest.mock('@bsky/sdk', () => ({
  setInterestsPref: 'interests',
  overwriteSavedFeeds: 'feeds',
  upsertProfile: 'profile',
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('#/state/queries/preferences', () => ({
  preferencesQueryKey: ['prefs'],
}))
jest.mock('#/state/queries/profile', () => ({
  RQKEY: (did: string) => ['profile', did],
}))
jest.mock('#/state/queries/listMembersQueries', () => ({
  getAllListMembers: (client: unknown, uri: string) => {
    mockEvents.push(['members', client === mockAppview, uri])
    return mockScenario === 'members-error'
      ? mockReject(mockReason)
      : Promise.resolve(mockMembers)
  },
}))
jest.mock('#/screens/Onboarding/onboardingFollow', () => ({
  bulkWriteFollows: (
    pds: unknown,
    app: unknown,
    dids: string[],
    via: unknown,
  ) => {
    mockEvents.push(['bulk', pds === mockPds, app === mockAppview, dids, via])
    if (mockScenario === 'deferred-bulk')
      return new Promise(resolve => {
        mockResolveBulk = () => resolve(new Map())
      })
    return mockScenario === 'bulk-error'
      ? mockReject(mockReason)
      : Promise.resolve(new Map())
  },
}))
jest.mock('#/lib/api/UploadBlob', () => ({
  uploadBlob: (client: unknown, uri: string, mime: string) => {
    mockEvents.push(['upload', client === mockPds, uri, mime])
    return Promise.resolve({
      get blob() {
        mockEvents.push(['blob-read', ++mockBlobReads])
        return mockBlobReads === 1 ? mockBlob : mockSecondBlob
      },
    })
  },
}))
jest.mock('../StepFinished/ValueProposition', () => {
  const make = ({
    finishOnboarding,
    saving,
  }: {
    finishOnboarding: () => Promise<void>
    saving: boolean
  }) => {
    mockFinish = finishOnboarding
    mockSetSavingStates.push(saving)
    return null
  }
  return {ValueProposition: make, make}
})
function normalize(value: unknown): unknown {
  if (value instanceof Error) return {name: value.name, message: value.message}
  if (typeof value === 'function') return 'function'
  if (Array.isArray(value)) return value.map(normalize)
  if (value !== null && typeof value === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(value).map(k => [k, normalize(Reflect.get(value, k))]),
    )
  return value
}
async function capture(scenario: string) {
  mockScenario = scenario
  mockEvents.length = 0
  mockBlobReads = 0
  mockSetSavingStates = []
  mockSeenProfile = undefined
  mockActive =
    scenario === 'no-pack'
      ? undefined
      : {uri: scenario === 'empty-uri' ? '' : mockUri}
  mockCurrentPack =
    scenario === 'no-list'
      ? {
          uri: mockUri,
          cid: mockCid,
          creator: mockPack.creator,
          record: mockPack.record,
        }
      : scenario === 'invalid-record'
        ? {
            ...mockPack,
            record: {unrecognized: true},
          }
        : mockPack
  if (scenario === 'list-getter-throw')
    mockCurrentPack = Object.defineProperty({...mockPack}, 'list', {
      get() {
        mockThrow(mockReason)
      },
    })
  mockExisting =
    scenario === 'empty-profile'
      ? null
      : {
          createdAt: 'existing-date',
          other: 'retained',
          [mockExtra]: 'retained-symbol',
        }
  mockState = {
    interestsStepResults: {selectedInterests: ['art', 'tech']},
    profileStepResults: {
      imageUri:
        scenario === 'default-avatar' ? undefined : 'synthetic://avatar',
      imageMime: 'image/png',
      image:
        scenario === 'default-avatar'
          ? undefined
          : {path: 'synthetic://avatar'},
      isCreatedAvatar: scenario === 'created-avatar',
    },
  }
  jest.useFakeTimers({now: new Date('2026-01-02T03:04:05.000Z')})
  let id = 0
  const spy = jest.spyOn(TID, 'nextStr').mockImplementation(() => String(++id))
  const r = render(createElement(StepFinished))
  try {
    let settled: unknown
    let pending!: Promise<void>
    const begin = () => {
      pending = mockFinish().then(
        () => {
          mockEvents.push(['settled'])
          settled = 'ok'
        },
        reason => {
          mockEvents.push(['settled-error', reason])
          settled = reason
        },
      )
    }
    if (scenario === 'deferred-bulk') {
      act(begin)
      await act(async () => {
        for (let i = 0; i < 8; i++) await Promise.resolve()
      })
      expect(mockSetSavingStates).toContain(true)
      await act(async () => {
        mockResolveBulk()
        await pending
      })
    } else
      await act(async () => {
        begin()
        for (let i = 0; i < 8; i++) {
          await Promise.resolve()
          mockEvents.push(['turn', i])
        }
        await pending
      })
    return {
      events: normalize(mockEvents),
      profile: normalize(mockSeenProfile),
      existing: normalize(mockExisting),
      blobReads: mockBlobReads,
      avatarIdentity:
        mockSeenProfile !== undefined &&
        Reflect.get(mockSeenProfile as object, 'avatar') === mockSecondBlob,
      rawRecordIdentity: mockSeenProfile === mockExisting,
      saving: mockSetSavingStates,
      settled,
    }
  } finally {
    r.unmount()
    spy.mockRestore()
    jest.useRealTimers()
  }
}
test('successful finish preserves microtask ordering, raw profile identity, extra feed fields and completion metrics', async () => {
  const result = await capture('success')
  const events = result.events as unknown[][]
  expect(events.map(e => e[0])).toEqual([
    'pack',
    'members',
    'turn',
    'bulk',
    'interests',
    'upload',
    'profile',
    'permission',
    'turn',
    'feeds',
    'blob-read',
    'blob-read',
    'turn',
    'profile-result',
    'turn',
    'metric',
    'turn',
    'turn',
    'invalidate',
    'invalidate',
    'turn',
    'turn',
    'active',
    'checked',
    'guide',
    'dispatch',
    'shell',
    'metric',
    'metric',
    'settled',
  ])
  expect(events).toContainEqual([
    'bulk',
    true,
    true,
    ['did:plc:bsky', 'did:plc:first', 'did:plc:second'],
    {uri: mockUri, cid: mockCid},
  ])
  expect(events).toContainEqual([
    'feeds',
    [
      {...mockDefaultFeed, id: '1'},
      {...mockTimeline, id: '2'},
      {...mockVideo, id: '3'},
      {type: 'feed', value: mockFeedUri, pinned: true, id: '4'},
    ],
  ])
  expect(result.blobReads).toBe(2)
  expect(result.avatarIdentity).toBe(true)
  expect(result.rawRecordIdentity).toBe(true)
  expect(result.profile).toEqual({
    createdAt: 'existing-date',
    other: 'retained',
    [mockExtra]: 'retained-symbol',
    avatar: mockSecondBlob,
    joinedViaStarterPack: {uri: mockUri, cid: mockCid},
    displayName: '',
  })
  expect(events).toContainEqual([
    'metric',
    'onboarding:finished:nextPressed',
    {
      usedStarterPack: true,
      starterPackName: 'Synthetic pack',
      starterPackCreator: mockPack.creator.did,
      starterPackUri: mockUri,
      profilesFollowed: 2,
      feedsPinned: 1,
    },
  ])
  expect(result.settled).toBe('ok')
})
test('no active pack follows only Bluesky and does not issue pack/member requests', async () => {
  const result = await capture('no-pack')
  const events = result.events as unknown[][]
  expect(events.some(e => e[0] === 'pack' || e[0] === 'members')).toBe(false)
  expect(events).toContainEqual([
    'bulk',
    true,
    true,
    ['did:plc:bsky'],
    undefined,
  ])
  expect(events).toContainEqual([
    'metric',
    'onboarding:finished:nextPressed',
    {
      usedStarterPack: false,
      starterPackName: undefined,
      starterPackCreator: undefined,
      starterPackUri: undefined,
      profilesFollowed: 0,
      feedsPinned: 0,
    },
  ])
})
test('absent existing profile creates the timestamp and preserves uploaded blob', async () => {
  const result = await capture('empty-profile')
  expect(result.profile).toEqual({
    avatar: mockSecondBlob,
    joinedViaStarterPack: {uri: mockUri, cid: mockCid},
    displayName: '',
    createdAt: '2026-01-02T03:04:05.000Z',
  })
  expect(result.avatarIdentity).toBe(true)
})
test.each([
  'pack-error',
  'members-error',
  'pack-null-response',
  'pack-undefined-rejection',
])('read failure does not block onboarding: %s', async scenario => {
  const result = await capture(scenario)
  const events = result.events as unknown[][]
  const reason =
    scenario === 'pack-null-response'
      ? {
          name: 'TypeError',
          message: "Cannot read properties of null (reading 'starterPack')",
        }
      : scenario === 'pack-undefined-rejection'
        ? undefined
        : mockReason
  expect(events).toContainEqual([
    'error',
    scenario === 'members-error'
      ? 'Failed to fetch Starter Pack list items'
      : 'Failed to fetch Starter Pack',
    {safeMessage: reason},
  ])
  expect(events).toContainEqual(['shell', {type: 'finish'}])
  expect(result.settled).toBe('ok')
})
test.each(['bulk-error', 'interests-error', 'profile-error'])(
  'save failure logs original reason and continues to completion: %s',
  async scenario => {
    const result = await capture(scenario)
    const events = result.events as unknown[][]
    expect(events).toContainEqual(['info', 'onboarding: bulk save failed'])
    expect(events).toContainEqual(['error', mockReason])
    expect(events).toContainEqual(['invalidate', ['prefs']])
    expect(events).toContainEqual(['shell', {type: 'finish'}])
    expect(result.settled).toBe('ok')
  },
)
test('asynchronous invalidation rejection is logged and completion continues', async () => {
  const result = await capture('invalidate-error')
  expect(result.events).toContainEqual(['error', mockReason])
  expect(result.events).toContainEqual(['shell', {type: 'finish'}])
  expect(result.settled).toBe('ok')
})
test.each(['invalidate-throw', 'list-getter-throw'])(
  'synchronous failures outside original catch reject without completion: %s',
  async scenario => {
    const result = await capture(scenario)
    expect(result.events).not.toContainEqual(['shell', {type: 'finish'}])
    expect(result.settled).toBe(mockReason)
  },
)
test('saving remains true until the deferred bulk write settles', async () => {
  const result = await capture('deferred-bulk')
  expect(result.saving).toContain(true)
  expect(result.saving.at(-1)).toBe(false)
  expect(result.events).toContainEqual(['shell', {type: 'finish'}])
})
