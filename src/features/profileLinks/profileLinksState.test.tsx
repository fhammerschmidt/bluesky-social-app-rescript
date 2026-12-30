// Real CID parsing is needed for SDK icon equality.
jest.unmock('multiformats/cid')
import {type PropsWithChildren} from 'react'
import {parseCid} from '@atproto/lex'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {renderHook} from '@testing-library/react-native'

import {app} from '#/lexicons'
import * as state from './profileLinksState'
import {type ProfileLink} from './profileLinkTypes'

const mockPut = jest.fn((_schema: unknown, _record: unknown, _opts: unknown) =>
  Promise.resolve<unknown>(undefined),
)
const mockCreate = jest.fn(
  (_schema: unknown, _record: unknown, _opts: unknown) =>
    Promise.resolve<unknown>(undefined),
)
const mockDelete = jest.fn((_schema: unknown, _opts: unknown) =>
  Promise.resolve<unknown>(undefined),
)
const mockGet = jest.fn((_schema: unknown, _opts: unknown) =>
  Promise.resolve<unknown>(undefined),
)
const mockPds = {
  put: mockPut,
  create: mockCreate,
  delete: mockDelete,
  get: mockGet,
}
const mockError = jest.fn((_message: string, _details: unknown) => {})
const mockNetwork = {network: true}
const mockMissing = {missing: true}
const mockIsNetwork = jest.fn((e: unknown) => e === mockNetwork)
let mockModeration: ModerationOpts | undefined
let mockRestricted = false
jest.mock('#/state/session', () => ({usePdsClient: () => mockPds}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/ageAssurance', () => ({
  useAgeAssurance: () => ({flags: {isAgeRestricted: mockRestricted}}),
}))
jest.mock('#/lib/api/UploadBlob', () => ({uploadBlob: jest.fn()}))
jest.mock('#/lib/media/mediaUtil', () => ({blobToDataUri: jest.fn()}))
jest.mock('#/lib/xrpcErrorPolicy', () => ({
  isRecordNotFoundError: (e: unknown) => e === mockMissing,
}))
jest.mock('#/lib/strings/errors', () => ({
  isNetworkError: (e: unknown) => mockIsNetwork(e),
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, details: unknown) => mockError(message, details),
  },
}))
jest.mock('#/state/queries', () => ({STALE: {MINUTES: {ONE: 60000}}}))
const DID = 'did:plc:kat'
const labeler = 'did:plc:labeler'
const uri = (key: string) => `at://${DID}/app.bsky.actor.link/${key}`
const icon = {
  $type: 'blob' as const,
  ref: parseCid('bafkreibq3lmclwphfiidatqr3jkvwrrxpcj3k27kb2zyx4gd4wngevqmta'),
  mimeType: 'image/png',
  size: 1024,
}
const portrait = {
  did: DID,
  handle: 'kat.test',
  links: [
    {uri: uri('a'), cid: 'cid-a', url: 'https://example.test/a'},
    {
      uri: uri('b'),
      cid: 'cid-b',
      url: 'https://example.test/b',
      labels: [
        {
          src: labeler,
          uri: uri('b'),
          val: 'porn',
          cts: '2026-10-15T00:00:00.000Z',
        },
      ],
    },
  ],
} as app.bsky.actor.defs.ProfileViewDetailed
const opts: ModerationOpts = {
  userDid: 'did:plc:viewer',
  prefs: {
    adultContentEnabled: false,
    labels: {porn: 'hide'},
    labelers: [{did: labeler, labels: {}}],
    mutedWords: [],
    hiddenPosts: [],
  },
  labelDefs: {},
}
const savedA: ProfileLink = {
  url: 'https://example.test/a',
  title: 'A',
  icon,
  uri: uri('a'),
  cid: 'cid-a',
}
const savedB: ProfileLink = {
  url: 'https://example.test/b',
  title: 'B',
  icon,
  uri: uri('b'),
  cid: 'cid-b',
}
const removed: ProfileLink = {
  url: 'https://example.test/c',
  uri: uri('c'),
  cid: 'cid-c',
}
const links: ProfileLink[] = [
  {...savedA, icon: {...icon}},
  {...savedB, title: 'Edited'},
  {url: 'https://example.test/new'},
]

async function cases(M: typeof state) {
  jest.clearAllMocks()
  mockModeration = undefined
  mockRestricted = false
  jest.useFakeTimers({now: new Date('2026-12-24T05:30:00.000Z')})
  const client = new QueryClient()
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  try {
    const view = renderHook(() => M.useProfileViewLinks(portrait))
    expect(view.result.current).toEqual([])
    mockModeration = opts
    view.rerender(undefined)
    expect(view.result.current).toEqual([
      {url: 'https://example.test/a', uri: uri('a'), cid: 'cid-a'},
    ])
    view.unmount()
    const restriction = renderHook(() => M.useCanEditProfileLinks())
    expect(restriction.result.current).toBe(true)
    mockRestricted = true
    restriction.rerender(undefined)
    expect(restriction.result.current).toBe(false)
    restriction.unmount()
    const write = renderHook(() => M.useWriteProfileLinks())
    const put = Promise.withResolvers<unknown>(),
      create = Promise.withResolvers<unknown>()
    mockPut.mockReturnValueOnce(put.promise)
    mockCreate.mockReturnValueOnce(create.promise)
    const pending = write.result.current(DID, links, [savedA, savedB, removed])
    // Both independent writes start immediately, unchanged link is not rewritten.
    expect(mockPut).toHaveBeenCalledTimes(1)
    expect(mockCreate).toHaveBeenCalledTimes(1)
    expect(mockDelete).not.toHaveBeenCalled()
    expect(mockPut.mock.lastCall?.[0]).toBe(app.bsky.actor.link)
    expect(mockCreate.mock.lastCall?.[0]).toBe(app.bsky.actor.link)
    const record = mockPut.mock.lastCall?.[1] as Record<string, unknown>
    expect(record).toStrictEqual({
      url: savedB.url,
      title: 'Edited',
      icon,
      createdAt: '2026-12-24T05:30:00.000Z',
    })
    expect(record.icon).toBe(icon)
    expect(mockPut.mock.lastCall?.[2]).toEqual({repo: DID, rkey: 'b'})
    expect(mockCreate.mock.lastCall?.[1]).toStrictEqual({
      url: links[2].url,
      title: undefined,
      icon: undefined,
      createdAt: '2026-12-24T05:30:00.000Z',
    })
    expect(mockCreate.mock.lastCall?.[2]).toEqual({repo: DID})
    let completed = false
    void pending.then(() => {
      completed = true
    })
    create.resolve({uri: uri('new'), cid: 'cid-new'})
    await create.promise
    await Promise.resolve()
    expect(completed).toBe(false)
    put.resolve({uri: uri('b'), cid: 'cid-b2'})
    const result = await pending
    expect(result.refs).toEqual([
      {uri: uri('a'), cid: 'cid-a'},
      {uri: uri('b'), cid: 'cid-b2'},
      {uri: uri('new'), cid: 'cid-new'},
    ])
    expect(mockDelete).not.toHaveBeenCalled()
    const raw = {RE_EXN_ID: 'SomeRawValue', extra: Symbol('raw')}
    mockDelete.mockRejectedValueOnce(raw)
    await result.deleteRemoved()
    expect(mockDelete.mock.lastCall?.[0]).toBe(app.bsky.actor.link)
    expect(mockDelete.mock.lastCall?.[1]).toEqual({repo: DID, rkey: 'c'})
    expect(mockIsNetwork.mock.lastCall?.[0]).toBe(raw)
    expect(
      (mockError.mock.lastCall?.[1] as {safeMessage: unknown}).safeMessage,
    ).toBe(raw)
    mockDelete.mockRejectedValueOnce(mockNetwork)
    await result.deleteRemoved()
    expect(mockError).toHaveBeenCalledTimes(1)
    // Native Promise rejection from put propagates without ReScript exception boxing.
    mockPut.mockRejectedValueOnce(raw)
    mockCreate.mockResolvedValueOnce({uri: uri('new'), cid: 'cid-new'})
    await expect(
      write.result.current(DID, links, [savedA, savedB, removed]),
    ).rejects.toBe(raw)
    expect(mockDelete).toHaveBeenCalledTimes(2)
    // null and undefined were distinct in the original icon equality check.
    const rawOld = {...savedA, icon: null} as unknown as ProfileLink
    const noIcon = {...savedA}
    delete noIcon.icon
    mockPut.mockClear()
    mockPut.mockResolvedValueOnce({uri: uri('a'), cid: 'cid-a2'})
    await write.result.current(DID, [noIcon], [rawOld])
    expect(mockPut).toHaveBeenCalledTimes(1)
    expect(
      (mockPut.mock.lastCall?.[1] as {icon?: unknown}).icon,
    ).toBeUndefined()
    const cache = renderHook(() => M.useSetOwnProfileLinksCache(), {wrapper})
    const symbol = Symbol('extra')
    const extra = {other: true}
    const openLink = {...links[0], extra, [symbol]: extra}
    cache.result.current(DID, [openLink, ...links.slice(1)], result.refs)
    const cached = client.getQueryData<
      (ProfileLink & {extra?: unknown; [symbol]?: unknown})[]
    >(['ownProfileLinks', {did: DID}, {}])!
    expect(cached.map(l => [l.uri, l.cid])).toEqual(
      result.refs.map(r => [r.uri, r.cid]),
    )
    expect(cached[0].extra).toBe(extra)
    expect(cached[0][symbol]).toBe(extra)
    expect(cached[0].icon).toBe(openLink.icon)
    expect(Object.keys(cached[0])).toEqual(Object.keys(openLink))
    cache.unmount()
    write.unmount()
    return {
      refs: result.refs,
      put: record,
      create: mockCreate.mock.lastCall?.[1],
      key: client.getQueryCache().getAll()[0].queryKey,
      deleted: mockDelete.mock.calls.map(c => c[1]),
    }
  } finally {
    client.clear()
    jest.useRealTimers()
  }
}
test('original SDK record writes, raw cleanup errors, moderation and structured cache', async () => {
  await cases(state)
})

test('original query shell retains structured key, missing link and raw rejection semantics', async () => {
  const client = new QueryClient({defaultOptions: {queries: {retry: false}}})
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  jest.clearAllMocks()
  mockGet.mockResolvedValueOnce({
    value: {
      links: [
        {uri: uri('a'), cid: 'cid-a'},
        {uri: uri('b'), cid: 'cid-b'},
      ],
    },
  })
  mockGet.mockResolvedValueOnce({
    uri: uri('a'),
    cid: 'cid-a',
    value: {url: 'https://example.test/a'},
  })
  mockGet.mockRejectedValueOnce(mockMissing)
  const query = renderHook(
    () => state.useOwnProfileLinksQuery(DID, {enabled: false}),
    {wrapper},
  )
  const result = await query.result.current.refetch({throwOnError: true})
  expect(result.data).toEqual([
    {url: 'https://example.test/a', uri: uri('a'), cid: 'cid-a'},
  ])
  expect(client.getQueryData(['ownProfileLinks', {did: DID}, {}])).toEqual(
    result.data,
  )
  const raw = {RE_EXN_ID: 'ForeignError', detail: Symbol('raw')}
  mockGet.mockRejectedValueOnce(raw)
  await expect(query.result.current.refetch({throwOnError: true})).rejects.toBe(
    raw,
  )
  query.unmount()
  client.clear()
})
