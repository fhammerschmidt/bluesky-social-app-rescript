import {type ReactNode} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {app, com} from '#/lexicons'
import * as PortContacts from './findContactsQueries'
import * as PortAvailability from './handleAvailability'
import * as PortHandle from './handleQueries'
import * as PortService from './service'
import * as PortConfig from './serviceConfig'
const mockEvents: unknown[] = []
const mockDid = 'did:plc:a'
const mockProfile = {did: mockDid, handle: 'synthetic.test'}
const mockOtherProfile = {did: 'did:plc:b', handle: 'other.test'}
const mockDuplicateProfile = {did: mockDid, handle: 'duplicate.test'}
const mockSymbols = Symbol('synthetic metadata')
const mockResultAvailable = {
  $type: 'com.atproto.temp.checkHandleAvailability#resultAvailable',
}
const mockSuggestions = [{handle: 'synthetic.test', method: 'mock'}]
const mockResultUnavailable = {
  $type: 'com.atproto.temp.checkHandleAvailability#resultUnavailable',
  suggestions: mockSuggestions,
}
let mockAvailabilityResult: unknown = mockResultAvailable
let mockResolution: unknown = {did: mockDid}
let mockServiceConfig: unknown = {
  checkEmailConfirmed: true,
  topicsEnabled: true,
  liveNow: [{did: mockDid, domains: ['example.test']}],
}
let mockFailure: unknown
const mockContactStatus = {
  syncStatus: {syncedAt: '2026-01-01T00:00:00Z', matchesCount: 2},
}
const mockPageOne = {
  cursor: 'next',
  matches: [mockProfile, mockOtherProfile],
  [mockSymbols]: 'one',
}
const mockPageTwo = {matches: [mockDuplicateProfile], [mockSymbols]: 'two'}
const mockDescribe = {
  availableUserDomains: ['.synthetic.test'],
  inviteCodeRequired: true,
}
function mockCall(method: unknown, ...args: unknown[]) {
  mockEvents.push(['call', method, ...args])
  if (mockFailure) {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw rejected values
    return Promise.reject(mockFailure)
  }
  if (method === com.atproto.identity.resolveHandle)
    return Promise.resolve(mockResolution)
  if (method === com.atproto.temp.checkHandleAvailability)
    return Promise.resolve({result: mockAvailabilityResult})
  if (method === app.bsky.actor.getProfile) return Promise.resolve(mockProfile)
  if (method === com.atproto.server.describeServer)
    return Promise.resolve(mockDescribe)
  if (method === app.bsky.unspecced.getConfig)
    return Promise.resolve(mockServiceConfig)
  if (method === app.bsky.contact.getSyncStatus)
    return Promise.resolve(mockContactStatus)
  if (method === app.bsky.contact.getMatches)
    return Promise.resolve(
      (args[0] as {cursor?: string}).cursor ? mockPageTwo : mockPageOne,
    )
  return Promise.resolve(undefined)
}
const mockClient = {
  call: (method: unknown, ...args: unknown[]) => mockCall(method, ...args),
}
jest.mock('#/state/session', () => ({
  useAppviewClient: () => mockClient,
  usePdsClient: () => mockClient,
}))
jest.mock('#/lib/lexClient', () => ({
  createServiceClient: (url: string) => {
    mockEvents.push(['factory', url])
    return mockClient
  },
}))
jest.mock('#/state/queries', () => ({
  STALE: {
    INFINITY: Infinity,
    MINUTES: {FIVE: 300000, ONE: 60000},
    SECONDS: {THIRTY: 30000},
  },
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
  }),
}))
jest.mock('#/lib/constants', () => ({
  BSKY_SERVICE: 'https://synthetic-bsky.test',
  BSKY_SERVICE_DID: 'did:web:bsky.social',
  PUBLIC_BSKY_SERVICE: 'https://synthetic-public.test',
}))
function wrapper(client: QueryClient) {
  return function Wrapper({children}: {children: ReactNode}) {
    return <QueryClientProvider client={client}>{children}</QueryClientProvider>
  }
}
function client() {
  return new QueryClient({
    defaultOptions: {
      queries: {retry: false, structuralSharing: false},
      mutations: {retry: false},
    },
  })
}
function normalize(value: unknown): unknown {
  if (value === com.atproto.identity.resolveHandle) return 'resolve'
  if (value === com.atproto.identity.updateHandle) return 'update'
  if (value === com.atproto.temp.checkHandleAvailability) return 'availability'
  if (value === com.atproto.server.describeServer) return 'describe'
  if (value === app.bsky.actor.getProfile) return 'profile'
  if (value === app.bsky.unspecced.getConfig) return 'config'
  if (value === app.bsky.contact.getSyncStatus) return 'status'
  if (value === app.bsky.contact.getMatches) return 'matches'
  if (value instanceof Error) return {name: value.name, message: value.message}
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(value).map(k => [k, normalize(Reflect.get(value, k))]),
    )
  return value
}
function reset() {
  mockEvents.length = 0
  mockFailure = undefined
  mockAvailabilityResult = mockResultAvailable
  mockResolution = {did: mockDid}
  mockServiceConfig = {
    checkEmailConfirmed: true,
    topicsEnabled: true,
    liveNow: [{did: mockDid, domains: ['example.test']}],
  }
}
it('matches handle fetch keys, native async adoption, raw callback receiver and nonawaited invalidation', async () => {
  for (const Queries of [PortHandle]) {
    reset()
    const c = client(),
      invalidate = jest
        .spyOn(c, 'invalidateQueries')
        .mockImplementation(() => new Promise(() => {}))
    const opts = {
      get onSuccess() {
        mockEvents.push('getter')
        return function (this: unknown, handle: string) {
          mockEvents.push(['success', this === opts, handle])
        }
      },
    }
    const {result, rerender, unmount} = renderHook(
      () => ({
        fetchHandle: Queries.useFetchHandle(),
        fetchDid: Queries.useFetchDid(),
        update: Queries.useUpdateHandleMutation(opts),
      }),
      {wrapper: wrapper(c)},
    )
    const handle = result.current.fetchHandle,
      did = result.current.fetchDid
    rerender({})
    expect(result.current.fetchHandle).toBe(handle)
    expect(result.current.fetchDid).toBe(did)
    expect(await handle('not-a-did')).toBe('not-a-did')
    expect(await handle(mockDid)).toBe(mockProfile.handle)
    expect(await did(mockDid)).toBe(mockDid)
    expect(await did('synthetic.test')).toBe(mockDid)
    expect(c.getQueryData(['handle', mockDid])).toBe(mockProfile)
    expect(c.getQueryData(['did', 'synthetic.test'])).toBe(mockDid)
    await act(async () => {
      expect(
        await result.current.update.mutateAsync({handle: 'synthetic.test'}),
      ).toBeUndefined()
    })
    expect(invalidate.mock.calls).toEqual([
      [{queryKey: ['handle', 'synthetic.test']}],
    ])
    expect(normalize(mockEvents)).toEqual([
      ['call', 'profile', {actor: mockDid}],
      ['call', 'resolve', {handle: 'synthetic.test'}],
      ['call', 'update', {handle: 'synthetic.test'}],
      'getter',
      ['success', true, 'synthetic.test'],
    ])
    unmount()
    c.clear()
  }
  const run = async (Queries: typeof PortHandle) => {
    const c = client(),
      trace: string[] = []
    jest.spyOn(c, 'fetchQuery').mockReturnValue(Promise.resolve(mockDid))
    const r = renderHook(() => Queries.useFetchDid(), {wrapper: wrapper(c)})
    const p = r.result
      .current('synthetic.test')
      .then(() => trace.push('settled'))
    queueMicrotask(() => {
      trace.push('first')
      queueMicrotask(() => {
        trace.push('second')
        queueMicrotask(() => trace.push('third'))
      })
    })
    await p
    await Promise.resolve()
    r.unmount()
    c.clear()
    return trace
  }
  expect(await run(PortHandle)).toEqual(['first', 'second', 'settled', 'third'])
})
it('matches service enablement, actual factory targets and config fallback', async () => {
  for (const url of [
    'bad',
    'https://example.test',
    'http://example.test/path',
    'file:///tmp/synthetic',
    'custom:thing',
    '//example.test',
  ]) {
    const run = async (Queries: typeof PortService) => {
      reset()
      const c = client()
      const r = renderHook(() => Queries.useServiceQuery(url), {
        wrapper: wrapper(c),
      })
      let valid = true
      try {
        new URL(url)
      } catch {
        valid = false
      }
      if (valid)
        await waitFor(() => expect(r.result.current.data).toBe(mockDescribe))
      const result = {
        data: r.result.current.data,
        events: normalize(mockEvents),
        key: Queries.RQKEY(url),
        status: r.result.current.fetchStatus,
      }
      r.unmount()
      c.clear()
      return result
    }
    const result = await run(PortService)
    let valid = true
    try {
      new URL(url)
    } catch {
      valid = false
    }
    expect(result.key).toEqual(['service', url])
    expect(result.status).toBe('idle')
    if (valid) {
      expect(result.data).toBe(mockDescribe)
      expect(result.events).toEqual([
        ['factory', url],
        ['call', 'describe'],
      ])
    } else {
      expect(result.data).toBeUndefined()
      expect(result.events).toEqual([])
    }
  }
  for (const config of [
    undefined,
    null,
    {},
    {checkEmailConfirmed: false, topicsEnabled: 1, liveNow: null},
    {
      checkEmailConfirmed: true,
      topicsEnabled: true,
      liveNow: [{did: mockDid, domains: ['example.test']}],
    },
    {
      get liveNow() {
        throw new Error('getter failure')
      },
    },
  ]) {
    const run = async (Queries: typeof PortConfig) => {
      reset()
      mockServiceConfig = config
      const c = client()
      const r = renderHook(() => Queries.useServiceConfigQuery(), {
        wrapper: wrapper(c),
      })
      await waitFor(() => expect(r.result.current.isSuccess).toBe(true))
      const result = {
        data: r.result.current.data,
        events: normalize(mockEvents),
      }
      r.unmount()
      c.clear()
      return result
    }
    const result = await run(PortConfig)
    expect(result.events).toEqual([['call', 'config']])
    let expected: unknown = {
      checkEmailConfirmed: false,
      topicsEnabled: false,
      liveNow: [],
    }
    if (config && typeof config === 'object') {
      try {
        const c = config as {
          checkEmailConfirmed?: boolean
          topicsEnabled?: unknown
          liveNow?: unknown
        }
        expected = {
          checkEmailConfirmed: Boolean(c.checkEmailConfirmed),
          topicsEnabled: Boolean(c.topicsEnabled),
          liveNow: c.liveNow ?? [],
        }
      } catch {}
    }
    expect(result.data).toStrictEqual(expected)
  }
})
it('matches availability schemas, restrictive service targets, raw errors and debounce query options', async () => {
  for (const targetDid of ['did:web:bsky.social', 'did:plc:other'])
    for (const availableResult of [
      mockResultAvailable,
      mockResultUnavailable,
      {$type: 'unknown'},
      undefined,
    ])
      for (const resolution of [{did: mockDid}, {did: ''}, undefined]) {
        const run = async (Queries: typeof PortAvailability) => {
          reset()
          mockAvailabilityResult = availableResult
          mockResolution = resolution
          let data: unknown
          try {
            data = await Queries.checkHandleAvailability(
              'synthetic.test',
              targetDid,
              {
                email: 'synthetic@example.test',
                birthDate: '2000-01-01T00:00:00Z',
              },
            )
          } catch (error) {
            data = normalize(error)
          }
          return {data, events: normalize(mockEvents)}
        }
        const result = await run(PortAvailability)
        if (targetDid === 'did:web:bsky.social') {
          expect(result.events).toEqual([
            ['factory', 'https://synthetic-bsky.test'],
            [
              'call',
              'availability',
              {
                handle: 'synthetic.test',
                birthDate: '2000-01-01T00:00:00Z',
                email: 'synthetic@example.test',
              },
            ],
          ])
          if (availableResult === mockResultAvailable)
            expect(result.data).toStrictEqual({available: true})
          else if (availableResult === mockResultUnavailable) {
            expect(result.data).toStrictEqual({
              available: false,
              suggestions: mockSuggestions,
            })
            expect((result.data as {suggestions: unknown}).suggestions).toBe(
              mockSuggestions,
            )
          } else
            expect(result.data).toEqual({
              name: 'Error',
              message:
                'Unexpected result of `checkHandleAvailability`: ' +
                String(JSON.stringify(availableResult)),
            })
        } else {
          expect(result.events).toEqual([
            ['factory', 'https://synthetic-public.test'],
            ['call', 'resolve', {handle: 'synthetic.test'}],
          ])
          expect(result.data).toStrictEqual({
            available: !(resolution && resolution.did),
          })
        }
      }
  for (const Queries of [PortAvailability]) {
    reset()
    const c = client()
    const r = renderHook(
      () =>
        Queries.useHandleAvailabilityQuery(
          {
            username: ' synthetic ',
            serviceDomain: '.test',
            serviceDid: 'did:web:bsky.social',
            enabled: true,
          },
          0,
        ),
      {wrapper: wrapper(c)},
    )
    await waitFor(() => expect(r.result.current.query.isSuccess).toBe(true))
    expect(r.result.current.query.data).toStrictEqual({available: true})
    expect(r.result.current.debouncedUsername).toBe('synthetic')
    expect(normalize(mockEvents)).toContainEqual([
      'metric',
      'signup:handleAvailable',
      {typeahead: true},
    ])
    r.unmount()
    c.clear()
  }
})
it('matches actual contact pagination, lazy mixed-cache traversal, exact profile identity, raw spread metadata and removal', async () => {
  for (const Queries of [PortContacts]) {
    reset()
    const c = client()
    const r = renderHook(
      () => ({
        status: Queries.useContactsSyncStatusQuery(),
        matches: Queries.useContactsMatchesQuery(),
      }),
      {wrapper: wrapper(c)},
    )
    await waitFor(() =>
      expect(r.result.current.matches.data?.pages[0]).toBe(mockPageOne),
    )
    await waitFor(() =>
      expect(r.result.current.status.data).toBe(mockContactStatus),
    )
    await act(async () => {
      await r.result.current.matches.fetchNextPage()
    })
    await waitFor(() =>
      expect(r.result.current.matches.data?.pages).toEqual([
        mockPageOne,
        mockPageTwo,
      ]),
    )
    expect(normalize(mockEvents)).toEqual([
      ['call', 'status', {}],
      ['call', 'matches', {cursor: undefined}],
      ['call', 'matches', {cursor: 'next'}],
    ])
    const matches = [
      {profile: mockProfile as never},
      {profile: mockOtherProfile as never},
    ]
    c.setQueryData(
      Queries.findContactsMatchesPassthroughQueryKey([
        mockDid,
        mockOtherProfile.did,
      ]),
      matches,
    )
    const key = Queries.findContactsGetMatchesQueryKey
    const prior = c.getQueryData(key) as {pages: (typeof mockPageOne)[]}
    const raw = {...prior, [mockSymbols]: 'cache'}
    c.setQueryData(key, raw)
    const spy = jest.spyOn(c, 'getQueriesData')
    const iter = Queries.findAllProfilesInQueryData(c, mockDid)
    expect(spy).not.toHaveBeenCalled()
    expect(iter.next().value).toBe(mockProfile)
    expect(spy).toHaveBeenCalledTimes(1)
    expect(iter.next().value).toBe(mockDuplicateProfile)
    expect(spy).toHaveBeenCalledTimes(1)
    expect(iter.next().value).toBe(mockProfile)
    expect(spy).toHaveBeenCalledTimes(2)
    expect(iter.next().done).toBe(true)
    act(() => Queries.optimisticRemoveMatch(c, mockDid))
    const updated = c.getQueryData(key) as typeof raw
    expect(updated[mockSymbols]).toBe('cache')
    expect(updated.pages.map(p => p[mockSymbols])).toEqual(['one', 'two'])
    expect(updated.pages[0].matches[0]).toBe(mockOtherProfile)
    expect(updated.pages[1].matches).toEqual([])
    expect(raw.pages[0].matches[0]).toBe(mockProfile)
    r.unmount()
    c.clear()
  }
})
it('preserves raw rejection identity and all caught fallback values without any extra service selection', async () => {
  for (const failure of [
    'synthetic failure',
    Symbol('raw'),
    new Error('synthetic'),
  ]) {
    for (const Queries of [PortAvailability]) {
      reset()
      mockFailure = failure
      await expect(
        Queries.checkHandleAvailability(
          'synthetic.test',
          'did:web:bsky.social',
          {},
        ),
      ).rejects.toBe(failure)
      expect(
        await Queries.checkHandleAvailability(
          'synthetic.test',
          'did:plc:other',
          {},
        ),
      ).toStrictEqual({available: true})
      expect(normalize(mockEvents)).toEqual([
        ['factory', 'https://synthetic-bsky.test'],
        [
          'call',
          'availability',
          {handle: 'synthetic.test', birthDate: undefined, email: undefined},
        ],
        ['factory', 'https://synthetic-public.test'],
        ['call', 'resolve', {handle: 'synthetic.test'}],
      ])
    }
    for (const Queries of [PortConfig]) {
      reset()
      mockFailure = failure
      const c = client()
      const r = renderHook(() => Queries.useServiceConfigQuery(), {
        wrapper: wrapper(c),
      })
      await waitFor(() => expect(r.result.current.isSuccess).toBe(true))
      expect(r.result.current.data).toStrictEqual({
        checkEmailConfirmed: false,
        topicsEnabled: false,
        liveNow: [],
      })
      r.unmount()
      c.clear()
    }
  }
})
it('matches debounce disable window and passthrough-cache profile identities', async () => {
  for (const Queries of [PortAvailability]) {
    reset()
    const c = client()
    const r = renderHook(
      ({name}: {name: string}) =>
        Queries.useHandleAvailabilityQuery(
          {
            username: name,
            serviceDomain: '.test',
            serviceDid: 'did:web:bsky.social',
            enabled: true,
          },
          25,
        ),
      {initialProps: {name: 'first'}, wrapper: wrapper(c)},
    )
    await waitFor(() => expect(r.result.current.query.isSuccess).toBe(true))
    r.rerender({name: 'second'})
    expect(r.result.current.debouncedUsername).toBe('first')
    expect(r.result.current.enabled).toBe(false)
    await waitFor(() =>
      expect(r.result.current.debouncedUsername).toBe('second'),
    )
    await waitFor(() => expect(r.result.current.query.isSuccess).toBe(true))
    expect(r.result.current.enabled).toBe(true)
    expect(normalize(mockEvents)).toContainEqual([
      'call',
      'availability',
      {handle: 'second.test', birthDate: undefined, email: undefined},
    ])
    r.unmount()
    c.clear()
  }
  for (const Queries of [PortContacts]) {
    reset()
    const c = client()
    const first = [{profile: mockProfile as never}],
      second = [{profile: mockDuplicateProfile as never}]
    const r = renderHook(
      ({matches}: {matches: typeof first}) =>
        Queries.useMatchesPassthroughQuery(matches),
      {initialProps: {matches: first}, wrapper: wrapper(c)},
    )
    expect(r.result.current).toBe(first)
    await waitFor(() =>
      expect(
        c.getQueryData(
          Queries.findContactsMatchesPassthroughQueryKey([mockDid]),
        ),
      ).toBe(first),
    )
    r.rerender({matches: second})
    expect(r.result.current).toBe(first)
    expect(r.result.current[0].profile).toBe(mockProfile)
    r.unmount()
    c.clear()
  }
})
