import {type PropsWithChildren} from 'react'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, cleanup, renderHook} from '@testing-library/react-native'

import {LikelyType, type LinkMeta} from '#/lib/link-meta/linkMeta'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {com} from '#/lexicons'
import {useUpsertLiveStatusMutation} from './liveStatusUpsert'

const did = 'did:plc:alice'
const account = {did}
let mockAccount: typeof account | null | undefined
const mockTrace: unknown[][] = []
const mockCall = jest.fn<Promise<unknown>, [unknown, unknown]>()
const mockPds = {call: mockCall}
const mockThumb = jest.fn<Promise<unknown>, [string]>()
const mockUpload = jest.fn<Promise<unknown>, [unknown, string, string]>()
const mockShadow = jest.fn<void, [QueryClient, string, unknown]>()
let mockCloseCallback: (() => void) | undefined
const mockControl = {
  close: (callback: () => void) => {
    mockTrace.push(['close'])
    mockCloseCallback = callback
  },
}
const mockAx = {
  metric: (name: string, value: unknown) =>
    mockTrace.push(['metric', name, value]),
  logger: {
    error: (name: string, value: unknown) =>
      mockTrace.push(['error', name, value]),
  },
}
const source = {path: 'thumb.png', mime: 'image/png'}
const blob = {ref: Symbol('raw blob')}
const meta: LinkMeta = {
  likelyType: LikelyType.HTML,
  url: 'https://example.test/live',
  image: 'https://example.test/image',
  description: 'Desc',
  title: 'Title',
}
const rawFailure = {
  get RE_EXN_ID() {
    throw new Error('must not inspect native rejection')
  },
}
const createdAt = '2026-03-08T06:30:00.000Z'

jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  usePdsClient: () => mockPds,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/lib/api/UploadBlob', () => ({
  uploadBlob: (...args: [unknown, string, string]) => mockUpload(...args),
}))
jest.mock('#/lib/api/resolve', () => ({
  imageToThumb: (uri: string) => mockThumb(uri),
}))
jest.mock('#/components/Dialog', () => ({useDialogContext: () => mockControl}))
jest.mock('#/components/Toast', () => ({
  show: (message: string) => mockTrace.push(['toast', message]),
}))
jest.mock('#/state/cache/profileShadow', () => ({
  updateProfileShadow: (...args: [QueryClient, string, unknown]) =>
    mockShadow(...args),
}))
// The original barrel exports other hooks which are not needed by this test.
jest.mock('#/features/liveNow/liveNowState', () => ({}))

let client: QueryClient
beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockCloseCallback = undefined
  mockAccount = account
  client = new QueryClient({
    defaultOptions: {
      mutations: {retry: false, gcTime: 0},
      queries: {gcTime: 0},
    },
  })
  i18n.loadAndActivate({locale: 'en', messages: en})
})
afterEach(async () => {
  await act(async () => {
    cleanup()
    client.clear()
    await new Promise(resolve => setTimeout(resolve, 0))
  })
})
function wrapper({children}: PropsWithChildren) {
  return (
    <I18nProvider i18n={i18n}>
      <QueryClientProvider client={client}>{children}</QueryClientProvider>
    </I18nProvider>
  )
}
function invalidSwap() {
  return new XrpcResponseError(
    getMain(com.atproto.repo.putRecord),
    new Response(JSON.stringify({error: 'InvalidSwap'}), {
      status: 400,
      headers: {'content-type': 'application/json'},
    }),
    {encoding: 'application/json', body: {error: 'InvalidSwap'}},
  )
}

function renderMutation(
  link: LinkMeta | null | undefined = meta,
  created?: string,
) {
  return renderHook(() => useUpsertLiveStatusMutation(90, link, created), {
    wrapper,
  })
}

test('edit uploads native thumbnail, retains swap CID, and defers shadow write with native spread', async () => {
  const symbol = Symbol('unknown external')
  const raw = {marker: true}
  mockThumb.mockResolvedValueOnce({source})
  mockUpload.mockResolvedValueOnce({blob})
  mockCall
    .mockResolvedValueOnce({cid: 'existing-cid'})
    .mockImplementationOnce((_method, params) => {
      const record = (
        params as {record: {embed: {external: Record<PropertyKey, unknown>}}}
      ).record
      record.embed.external[symbol] = raw
      Object.defineProperty(record.embed.external, 'extra', {
        enumerable: true,
        get() {
          return raw
        },
      })
      return Promise.resolve({})
    })
  const {result} = renderMutation(meta, createdAt)
  let value: Awaited<ReturnType<typeof result.current.mutateAsync>> | undefined
  await act(async () => {
    value = await result.current.mutateAsync()
  })
  expect(mockThumb.mock.calls).toEqual([[meta.image]])
  expect(mockUpload.mock.calls).toEqual([[mockPds, source.path, source.mime]])
  const record = value?.record
  expect(record).toMatchObject({
    $type: 'app.bsky.actor.status',
    status: 'app.bsky.actor.status#live',
    durationMinutes: 90,
    createdAt,
    embed: {
      $type: 'app.bsky.embed.external',
      external: {
        $type: 'app.bsky.embed.external#external',
        uri: meta.url,
        title: meta.title,
        description: meta.description,
        thumb: blob,
      },
    },
  })
  expect(record?.embed?.external.thumb).toBe(blob)
  expect(mockCall.mock.calls).toEqual([
    [
      com.atproto.repo.getRecord,
      {repo: did, collection: 'app.bsky.actor.status', rkey: 'self'},
    ],
    [
      com.atproto.repo.putRecord,
      {
        repo: did,
        collection: 'app.bsky.actor.status',
        rkey: 'self',
        record,
        swapRecord: 'existing-cid',
      },
    ],
  ])
  expect((mockCall.mock.calls[1]?.[1] as {record: unknown}).record).toBe(record)
  expect(mockTrace).toEqual([
    ['metric', 'live:edit', {duration: 90}],
    ['toast', 'You are now live!'],
    ['close'],
  ])
  expect(mockShadow).not.toHaveBeenCalled()
  mockCloseCallback?.()
  const update = mockShadow.mock.calls[0]?.[2] as {
    status: {record: unknown; embed: {external: Record<PropertyKey, unknown>}}
  }
  expect(mockShadow.mock.calls[0]?.slice(0, 2)).toEqual([client, did])
  expect(update.status).toMatchObject({
    $type: 'app.bsky.actor.defs#statusView',
    status: 'app.bsky.actor.status#live',
    isActive: true,
    expiresAt: '2026-03-08T08:00:00.000Z',
    embed: {
      $type: 'app.bsky.embed.external#view',
      external: {
        $type: 'app.bsky.embed.external#viewExternal',
        title: meta.title,
        description: meta.description,
        uri: meta.url,
        thumb: meta.image,
        extra: raw,
      },
    },
  })
  expect(update.status.record).toBe(record)
  expect(update.status.embed.external[symbol]).toBe(raw)
  expect(update.status.embed.external.extra).toBe(raw)
})

test('raw thumbnail rejection logs unchanged and continues with present undefined thumb', async () => {
  mockThumb.mockResolvedValueOnce({source})
  mockUpload.mockRejectedValueOnce(rawFailure)
  mockCall.mockRejectedValueOnce(rawFailure).mockResolvedValueOnce({})
  const {result} = renderMutation(meta, '')
  await act(async () => {
    await result.current.mutateAsync()
  })
  const record = (
    mockCall.mock.calls[1]?.[1] as {
      record: {embed: {external: {thumb?: unknown}}}
    }
  ).record
  expect(Object.hasOwn(record.embed.external, 'thumb')).toBe(true)
  expect(record.embed.external.thumb).toBeUndefined()
  expect(mockCall.mock.calls[1]?.[1]).toMatchObject({swapRecord: null})
  expect(mockTrace[0]).toEqual([
    'error',
    'Failed to upload thumbnail for live status',
    {url: meta.url, image: meta.image, safeMessage: rawFailure},
  ])
  expect((mockTrace[0]?.[2] as {safeMessage: unknown}).safeMessage).toBe(
    rawFailure,
  )
  expect(mockTrace.slice(1)).toEqual([
    ['metric', 'live:create', {duration: 90}],
    ['toast', 'You are now live!'],
    ['close'],
  ])
})

test('actual SDK InvalidSwap error retries read and write with fresh CID', async () => {
  mockCall
    .mockResolvedValueOnce({cid: 'old'})
    .mockRejectedValueOnce(invalidSwap())
    .mockResolvedValueOnce({cid: 'new'})
    .mockResolvedValueOnce({})
  const {result} = renderMutation(null, createdAt)
  await act(async () => {
    await result.current.mutateAsync()
  })
  expect(mockCall.mock.calls.map(([method]) => method)).toEqual([
    com.atproto.repo.getRecord,
    com.atproto.repo.putRecord,
    com.atproto.repo.getRecord,
    com.atproto.repo.putRecord,
  ])
  expect(mockCall.mock.calls[1]?.[1]).toMatchObject({swapRecord: 'old'})
  expect(mockCall.mock.calls[3]?.[1]).toMatchObject({swapRecord: 'new'})
  expect((mockCall.mock.calls[1]?.[1] as {record: unknown}).record).toBe(
    (mockCall.mock.calls[3]?.[1] as {record: unknown}).record,
  )
  expect(mockThumb).not.toHaveBeenCalled()
  expect(mockTrace).toEqual([
    ['metric', 'live:edit', {duration: 90}],
    ['toast', 'You are now live!'],
    ['close'],
  ])
})

test('raw write rejection logs same value without retry or close', async () => {
  mockCall.mockResolvedValueOnce({cid: ''}).mockRejectedValueOnce(rawFailure)
  const {result} = renderMutation(null)
  await act(async () => {
    await expect(result.current.mutateAsync()).rejects.toBe(rawFailure)
  })
  expect(mockCall).toHaveBeenCalledTimes(2)
  expect(mockCall.mock.calls[1]?.[1]).toMatchObject({swapRecord: null})
  expect(mockTrace).toEqual([
    [
      'error',
      'Failed to upsert live status',
      {url: undefined, image: undefined, safeMessage: rawFailure},
    ],
  ])
  expect((mockTrace[0]?.[2] as {safeMessage: unknown}).safeMessage).toBe(
    rawFailure,
  )
})

test('null image fallback creates raw undefined embed and localized success with no thumbnail', async () => {
  i18n.loadAndActivate({locale: 'de', messages: de})
  mockCall.mockResolvedValueOnce({}).mockResolvedValueOnce({})
  const {result} = renderMutation(null, createdAt)
  await act(async () => {
    await result.current.mutateAsync()
  })
  const record = (mockCall.mock.calls[1]?.[1] as {record: {embed?: unknown}})
    .record
  expect(Object.hasOwn(record, 'embed')).toBe(true)
  expect(record.embed).toBeUndefined()
  expect(mockTrace[1]?.[1]).toBe('Du bist jetzt live!')
  expect(mockThumb).not.toHaveBeenCalled()
  mockCloseCallback?.()
  expect(mockShadow.mock.calls[0]?.[2]).toMatchObject({
    status: {embed: undefined, record},
  })
})

test('not logged in rejects before any native side effects', async () => {
  mockAccount = undefined
  const {result} = renderMutation(meta)
  await act(async () => {
    await expect(result.current.mutateAsync()).rejects.toThrow('Not logged in')
  })
  expect(mockThumb).not.toHaveBeenCalled()
  expect(mockCall).not.toHaveBeenCalled()
  expect(mockTrace).toEqual([
    [
      'error',
      'Failed to upsert live status',
      {url: meta.url, image: meta.image, safeMessage: expect.any(Error)},
    ],
  ])
})

test('native thumbnail and upload completions start the next operation in the original continuation', async () => {
  let beginThumbnail!: () => void
  const started = new Promise<void>(resolve => {
    beginThumbnail = resolve
  })
  let finishThumbnail!: (value: unknown) => void
  const pendingThumbnail = new Promise<unknown>(resolve => {
    finishThumbnail = resolve
  })
  let finishUpload!: (value: unknown) => void
  const pendingUpload = new Promise<unknown>(resolve => {
    finishUpload = resolve
  })
  mockThumb.mockImplementationOnce(() => {
    beginThumbnail()
    return pendingThumbnail
  })
  mockUpload.mockReturnValueOnce(pendingUpload)
  mockCall.mockResolvedValueOnce({cid: 'existing'}).mockResolvedValueOnce({})
  const {result} = renderMutation(meta, createdAt)
  await act(async () => {
    const pending = result.current.mutateAsync()
    await started
    finishThumbnail({source})
    await Promise.resolve()
    expect(mockUpload).toHaveBeenCalledWith(mockPds, source.path, source.mime)
    expect(mockCall).not.toHaveBeenCalled()
    finishUpload({blob})
    await Promise.resolve()
    expect(mockCall).toHaveBeenCalledWith(com.atproto.repo.getRecord, {
      repo: did,
      collection: 'app.bsky.actor.status',
      rkey: 'self',
    })
    await pending
  })
})
