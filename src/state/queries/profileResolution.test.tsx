import {type PropsWithChildren} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {com} from '#/lexicons'
import {
  precacheResolvedUri,
  RQKEY,
  useResolveDidQuery,
  useResolveUriQuery,
} from './resolveUri'
import {
  unstableCacheProfileView,
  unstableProfileViewCacheQueryKey,
  useUnstableProfileViewCache,
} from './unstableProfileCache'

const owner = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'owner.test',
  displayName: 'Owner',
} as const
const other = {
  did: 'did:plc:zyxwvutsrqponmlkjihgfedc',
  handle: owner.handle,
  displayName: 'Other',
} as const
let mockResponse: {did: string}
let mockError: unknown
const mockCall = jest.fn((_method: unknown, _params: object) => {
  if (mockError !== undefined) {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- deliberate raw rejection identity.
    return Promise.reject(mockError)
  }
  return Promise.resolve(mockResponse)
})
const mockClient = {call: mockCall}
jest.mock('#/state/session', () => ({useAppviewClient: () => mockClient}))
// Keep the original module re-export boundary while isolating unrelated
// profile-query dependencies from the actual cache and resolution hooks.
jest.mock('./profile', () => ({
  useUnstableProfileViewCache: jest.requireActual<
    typeof import('./unstableProfileCache')
  >('./unstableProfileCache').useUnstableProfileViewCache,
}))
let client: QueryClient
beforeEach(() => {
  jest.clearAllMocks()
  mockResponse = {did: owner.did}
  mockError = undefined
  client = new QueryClient({
    defaultOptions: {queries: {retry: false, gcTime: Infinity}},
  })
})
afterEach(() => client.clear())
function Wrapper({children}: PropsWithChildren) {
  return <QueryClientProvider client={client}>{children}</QueryClientProvider>
}
test('cache writes both exact string keys in initial order, retains the raw profile, and memoizes the read callback', () => {
  const keys: unknown[] = []
  const unsubscribe = client.getQueryCache().subscribe(event => {
    if (event.type === 'updated') keys.push(event.query.queryKey)
  })
  unstableCacheProfileView(client, owner)
  unsubscribe()
  expect(keys).toEqual([
    ['unstableProfileViewCache', owner.handle],
    ['unstableProfileViewCache', owner.did],
  ])
  expect(
    client.getQueryData(unstableProfileViewCacheQueryKey(owner.handle)) ===
      owner,
  ).toBe(true)
  expect(
    client.getQueryData(unstableProfileViewCacheQueryKey(owner.did)) === owner,
  ).toBe(true)
  const hook = renderHook(() => useUnstableProfileViewCache(), {
    wrapper: Wrapper,
  })
  const get = hook.result.current.getUnstableProfile
  expect(get(owner.handle) === owner).toBe(true)
  expect(get('missing.test')).toBeUndefined()
  hook.rerender({})
  expect(hook.result.current.getUnstableProfile === get).toBe(true)
  act(() => unstableCacheProfileView(client, other))
  expect(get(owner.handle)?.did).toBe(other.did)
  expect(get(owner.did) === owner).toBe(true)
})
test('direct DID remains a query result without a handle lookup', async () => {
  const hook = renderHook(() => useResolveDidQuery(owner.did), {
    wrapper: Wrapper,
  })
  await waitFor(() => expect(hook.result.current.data).toBe(owner.did))
  expect(mockCall).not.toHaveBeenCalled()
  expect(RQKEY(owner.did)).toEqual(['resolved-did', owner.did])
  expect(client.getQueryData(RQKEY(owner.did))).toBe(owner.did)
})
test('handle uses actual appview lexicon method and raw handle parameter', async () => {
  const hook = renderHook(() => useResolveDidQuery(owner.handle), {
    wrapper: Wrapper,
  })
  await waitFor(() => expect(hook.result.current.data).toBe(owner.did))
  expect(mockCall).toHaveBeenCalledTimes(1)
  expect(
    mockCall.mock.lastCall?.[0] === com.atproto.identity.resolveHandle,
  ).toBe(true)
  expect(mockCall.mock.lastCall?.[1]).toEqual({handle: owner.handle})
})
test('missing input is disabled with empty-string key; explicit null has the same behavior', () => {
  const hook = renderHook(
    ({input}: {input: string | undefined}) => useResolveDidQuery(input),
    {wrapper: Wrapper, initialProps: {input: undefined}},
  )
  expect(hook.result.current.data).toBeUndefined()
  expect(hook.result.current.fetchStatus).toBe('idle')
  expect(
    client
      .getQueryCache()
      .find({queryKey: ['resolved-did', '']})
      ?.isActive(),
  ).toBe(false)
  hook.rerender({input: null as unknown as undefined})
  expect(hook.result.current.fetchStatus).toBe('idle')
  expect(mockCall).not.toHaveBeenCalled()
})
test('initial profile cache avoids immediate lookup and invalidation still refetches via appview', async () => {
  unstableCacheProfileView(client, owner)
  const hook = renderHook(() => useResolveDidQuery(owner.handle), {
    wrapper: Wrapper,
  })
  expect(hook.result.current.data).toBe(owner.did)
  expect(mockCall).not.toHaveBeenCalled()
  mockResponse = {did: other.did}
  await act(async () => {
    await client.invalidateQueries({queryKey: RQKEY(owner.handle)})
  })
  await waitFor(() => expect(hook.result.current.data).toBe(other.did))
  expect(mockCall).toHaveBeenCalledTimes(1)
})
test('precache uses the exact key and avoids a new query fetch', () => {
  precacheResolvedUri(client, owner.handle, other.did)
  expect(client.getQueryData(RQKEY(owner.handle))).toBe(other.did)
  const hook = renderHook(() => useResolveDidQuery(owner.handle), {
    wrapper: Wrapper,
  })
  expect(hook.result.current.data).toBe(other.did)
  expect(mockCall).not.toHaveBeenCalled()
})
test('URI selector replaces host and preserves collection and rkey with real AtUri', async () => {
  const hook = renderHook(
    () => useResolveUriQuery(`at://${owner.handle}/app.bsky.feed.post/entry`),
    {wrapper: Wrapper},
  )
  await waitFor(() =>
    expect(hook.result.current.data).toEqual({
      did: owner.did,
      uri: `at://${owner.did}/app.bsky.feed.post/entry`,
    }),
  )
  expect(mockCall).toHaveBeenCalledTimes(1)
  expect(client.getQueryData(RQKEY(owner.handle))).toBe(owner.did)
})
test('query rejection preserves raw reason identity', async () => {
  const raw = {reason: Symbol('raw failure')}
  mockError = raw
  const hook = renderHook(() => useResolveDidQuery(owner.handle), {
    wrapper: Wrapper,
  })
  await waitFor(() => expect(hook.result.current.isError).toBe(true))
  expect(Object.is(hook.result.current.error, raw)).toBe(true)
  expect(mockCall).toHaveBeenCalledTimes(1)
})
