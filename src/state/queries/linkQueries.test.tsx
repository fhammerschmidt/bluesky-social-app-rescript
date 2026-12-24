import {type PropsWithChildren} from 'react'
import {type Client} from '@atproto/lex'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {type ResolvedLink} from '#/lib/api/resolve'
import {type Gif} from '#/features/gifPicker/types'
import {
  fetchResolveGifQuery,
  fetchResolveLinkQuery,
  precacheResolveLinkQuery,
  resolveLinkQueryOptions,
  RQKEY_GIF,
  RQKEY_GIF_ROOT,
  RQKEY_LINK,
  RQKEY_LINK_ROOT,
  useResolveGifQuery,
  useResolveLinkQuery,
} from './resolveLink'
import {RQKEY, useResolvedStarterPackShortLink} from './resolveShortLink'
import {useShortenLink} from './shortenLink'

const url = 'https://example.test/article'
const resolved = {
  type: 'external',
  uri: url,
  title: 'Example',
  description: 'Description',
  thumb: undefined,
} satisfies ResolvedLink
const gif = {
  created: 0,
  hasaudio: false,
  id: 'gif',
  media_formats: {
    gif: {
      url: 'https://example.test/gif',
      dims: [64, 64],
      duration: 1,
      size: 1,
    },
    preview: {
      url: 'https://example.test/preview',
      dims: [64, 64],
      duration: 1,
      size: 1,
    },
    tinygif: {
      url: 'https://example.test/tiny',
      dims: [64, 64],
      duration: 1,
      size: 1,
    },
  },
  tags: [],
  title: 'GIF',
  content_description: 'Alt',
  itemurl: 'https://example.test/item',
  hascaption: false,
  flags: '',
  url: 'https://example.test/gif-item',
} satisfies Gif
const mockAppview = {kind: 'appview'} as unknown as Client
const mockChat = {kind: 'chat'} as unknown as Client
const clients = {appviewClient: mockAppview, chatClient: mockChat}
function deferred<T>() {
  let resolve!: (value: T) => void
  let reject!: (error: unknown) => void
  const promise = new Promise<T>((res, rej) => {
    resolve = res
    reject = rej
  })
  return {promise, resolve, reject}
}
let mockLink: ReturnType<typeof deferred<ResolvedLink>>
let mockGif: ReturnType<typeof deferred<typeof resolved>>
let mockShortResponse: string
let mockShortFailures: number
const mockResolveLink = jest.fn(
  (_clients: object, _url: string) => mockLink.promise,
)
const mockResolveGif = jest.fn((_gif: Gif) => mockGif.promise)
const mockResolveShort = jest.fn((_url: string) => {
  if (mockShortFailures > 0) {
    mockShortFailures--
    return Promise.reject(new Error('retry'))
  }
  return Promise.resolve(mockShortResponse)
})
const mockLogger = jest.fn((_message: string, _details: object) => {})
jest.mock('#/lib/api/resolve', () => ({
  resolveLink: (clients: object, url: string) => mockResolveLink(clients, url),
  resolveGif: (gif: Gif) => mockResolveGif(gif),
}))
jest.mock('#/lib/link-meta/resolve-short-link', () => ({
  resolveShortLink: (url: string) => mockResolveShort(url),
}))
jest.mock('#/state/session', () => ({
  useAppviewClient: () => mockAppview,
  useChatClient: () => mockChat,
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, details: object) => mockLogger(message, details),
  },
}))
let client: QueryClient
let mockFetch: jest.SpiedFunction<typeof fetch>
beforeEach(() => {
  jest.clearAllMocks()
  mockLink = deferred()
  mockGif = deferred()
  mockShortResponse = 'https://bsky.app/start/owner.test/current'
  mockShortFailures = 0
  client = new QueryClient({
    defaultOptions: {queries: {retry: false, retryDelay: 0, gcTime: Infinity}},
  })
  mockFetch = jest.spyOn(globalThis, 'fetch')
})
afterEach(() => {
  client.clear()
  mockFetch.mockRestore()
})
function Wrapper({children}: PropsWithChildren) {
  return <QueryClientProvider client={client}>{children}</QueryClientProvider>
}
test('resolveLinkQueryOptions returns original direct Promise, exact key/stale time and raw clients', () => {
  const opts = resolveLinkQueryOptions(clients, url)
  expect(RQKEY_LINK_ROOT).toBe('resolve-link')
  expect(RQKEY_LINK(url)).toEqual(['resolve-link', url])
  expect(opts.queryKey).toEqual(['resolve-link', url])
  expect(opts.staleTime).toBe(60 * 60 * 1000)
  expect(opts.queryFn() === mockLink.promise).toBe(true)
  expect(mockResolveLink.mock.lastCall?.[0] === clients).toBe(true)
  expect(mockResolveLink.mock.lastCall?.[1]).toBe(url)
})
test('actual fetchQuery cache and hook reuse the raw resolved object', async () => {
  const pending = fetchResolveLinkQuery(client, clients, url)
  expect(mockResolveLink.mock.lastCall?.[0] === clients).toBe(true)
  mockLink.resolve(resolved)
  expect((await pending) === resolved).toBe(true)
  expect(client.getQueryData(RQKEY_LINK(url)) === resolved).toBe(true)
  const hook = renderHook(() => useResolveLinkQuery(url), {wrapper: Wrapper})
  expect(hook.result.current.data === resolved).toBe(true)
  expect(mockResolveLink).toHaveBeenCalledTimes(1)
})
test('precache uses the exact key and no new client request', () => {
  precacheResolveLinkQuery(client, url, resolved)
  const hook = renderHook(() => useResolveLinkQuery(url), {wrapper: Wrapper})
  expect(hook.result.current.data === resolved).toBe(true)
  expect(mockResolveLink).not.toHaveBeenCalled()
})
test('uncached link hook passes both actual clients and raw URL, then returns same result', async () => {
  const hook = renderHook(() => useResolveLinkQuery(url), {wrapper: Wrapper})
  expect(mockResolveLink).toHaveBeenCalledWith(clients, url)
  const params = mockResolveLink.mock.lastCall![0] as typeof clients
  expect(
    params.appviewClient === mockAppview && params.chatClient === mockChat,
  ).toBe(true)
  await act(async () => {
    mockLink.resolve(resolved)
    await Promise.resolve()
  })
  await waitFor(() => expect(hook.result.current.data === resolved).toBe(true))
})
test('GIF fetch and hook use raw GIF reference and independent cache, no ATProto link call', async () => {
  const pending = fetchResolveGifQuery(client, gif)
  expect(RQKEY_GIF_ROOT).toBe('resolve-gif')
  expect(RQKEY_GIF(gif.url)).toEqual(['resolve-gif', gif.url])
  expect(mockResolveGif.mock.lastCall?.[0] === gif).toBe(true)
  mockGif.resolve(resolved)
  expect((await pending) === resolved).toBe(true)
  const hook = renderHook(() => useResolveGifQuery(gif), {wrapper: Wrapper})
  expect(hook.result.current.data === resolved).toBe(true)
  expect(mockResolveGif).toHaveBeenCalledTimes(1)
  expect(mockResolveLink).not.toHaveBeenCalled()
})
test('starter pack short link exact key/URL, one retry, real parsing and stale time', async () => {
  mockShortFailures = 1
  const hook = renderHook(
    () => useResolvedStarterPackShortLink({code: 'abc'}),
    {wrapper: Wrapper},
  )
  await waitFor(() =>
    expect(hook.result.current.data).toEqual({
      name: 'owner.test',
      rkey: 'current',
    }),
  )
  expect(mockResolveShort.mock.calls).toEqual([
    ['https://go.bsky.app/abc'],
    ['https://go.bsky.app/abc'],
  ])
  expect(RQKEY('abc')).toEqual(['resolved-short-link', 'abc'])
  const query = client.getQueryCache().find({queryKey: RQKEY('abc')})
  expect(query?.options).toMatchObject({retry: 1, staleTime: 60 * 60 * 1000})
})
test('empty short code is disabled and invalid resolved link returns null', async () => {
  const hook = renderHook(
    ({code}: {code: string}) => useResolvedStarterPackShortLink({code}),
    {wrapper: Wrapper, initialProps: {code: ''}},
  )
  expect(hook.result.current.fetchStatus).toBe('idle')
  expect(mockResolveShort).not.toHaveBeenCalled()
  mockShortResponse = 'https://example.test/not-a-starter-pack'
  hook.rerender({code: 'invalid'})
  await waitFor(() => expect(hook.result.current.data).toBeNull())
})
test('shorten success returns native json Promise without extra await and exact request body', async () => {
  const fetchResult = deferred<Response>()
  const jsonResult = deferred<{url: string}>()
  const json = jest.fn(() => jsonResult.promise)
  mockFetch.mockReturnValue(fetchResult.promise)
  const hook = renderHook(() => useShortenLink())
  const action = hook.result.current(
    'https://bsky.app/start/owner.test/current?other=1#fragment',
  )
  expect(mockFetch).toHaveBeenCalledWith('https://go.bsky.app/link', {
    method: 'POST',
    body: '{"path":"/start/owner.test/current"}',
    headers: {'Content-Type': 'application/json'},
  })
  let settled = false
  const observed = action.then(value => {
    settled = true
    return value
  })
  fetchResult.resolve({ok: true, status: 200, json} as unknown as Response)
  await Promise.resolve()
  expect(json).toHaveBeenCalledTimes(1)
  expect(settled).toBe(false)
  const value = {url: 'https://go.bsky.app/abc'}
  jsonResult.resolve(value)
  await Promise.resolve()
  expect(settled).toBe(false)
  expect((await observed) === value).toBe(true)
  expect(mockLogger).not.toHaveBeenCalled()
})
test('non-ok shorten returns immediate original input and raw status log', async () => {
  const fetchResult = deferred<Response>()
  const json = jest.fn()
  mockFetch.mockReturnValue(fetchResult.promise)
  const hook = renderHook(() => useShortenLink())
  let settled = false
  const action = hook.result.current(url).then(value => {
    settled = true
    return value
  })
  fetchResult.resolve({ok: false, status: 418, json} as unknown as Response)
  await Promise.resolve()
  expect(mockLogger).toHaveBeenCalledWith('Failed to shorten link', {
    safeMessage: 418,
  })
  expect(json).not.toHaveBeenCalled()
  expect(settled).toBe(false)
  await Promise.resolve()
  expect(settled).toBe(true)
  expect(await action).toEqual({url})
})
test('fetch and json raw rejection identity and invalid URL reject without an extra catch', async () => {
  const hook = renderHook(() => useShortenLink())
  const raw = {reason: Symbol('raw fetch')}
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- raw JS rejection oracle.
  mockFetch.mockRejectedValueOnce(raw)
  await expect(hook.result.current(url)).rejects.toBe(raw)
  const reason = Symbol('raw json')
  mockFetch.mockResolvedValueOnce({
    ok: true,
    json: () => {
      // oxlint-disable-next-line typescript/only-throw-error -- deliberate arbitrary raw synchronous throw.
      throw reason
    },
  } as unknown as Response)
  await expect(hook.result.current(url)).rejects.toBe(reason)
  await expect(hook.result.current('not a URL')).rejects.toBeInstanceOf(
    TypeError,
  )
  expect(mockFetch).toHaveBeenCalledTimes(2)
  expect(mockLogger).not.toHaveBeenCalled()
})
