jest.unmock('multiformats/cid')

import {type PropsWithChildren} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {app, com} from '#/lexicons'
import * as bsky from '#/types/bsky'
import * as queries from './starterPackQueries'

const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const other = 'did:plc:zzzzzzzzzzzzzzzzzzzzzzzz'
const packUri = `at://${did}/app.bsky.graph.starterpack/pack`
const listUri = `at://${did}/app.bsky.graph.list/list`
const cid = 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
const createdAt = '2026-01-02T03:04:05.000Z'
const creator = {did, handle: 'creator.test'}
const packRecord = {
  $type: 'app.bsky.graph.starterpack',
  name: 'Pack',
  list: listUri,
  createdAt,
}
const recordRef = {uri: packUri, cid}
const listRef = {uri: listUri, cid}
const feed = {
  uri: `at://${did}/app.bsky.feed.generator/feed`,
  did: other,
  cid,
  creator,
  indexedAt: createdAt,
  displayName: 'Feed',
}
const currentPack = {
  $type: 'app.bsky.graph.defs#starterPackView',
  uri: packUri,
  cid,
  record: packRecord,
  creator,
  list: {
    uri: listUri,
    cid,
    name: 'List',
    purpose: 'app.bsky.graph.defs#referencelist',
  },
  indexedAt: createdAt,
}
const typedPack = currentPack as unknown as app.bsky.graph.defs.StarterPackView
const typedFeed = feed as app.bsky.feed.defs.GeneratorView
const key = ['starter-pack', did, 'pack']
const mockAppCall = jest.fn(
  (_method: unknown, _params: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockPdsCall = jest.fn(
  (_method: unknown, _params: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockCreate = jest.fn(
  (_schema: unknown, _data: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockDelete = jest.fn(
  (_schema: unknown, _data: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
jest.mock('#/state/session', () => ({
  useAppviewClient: () => ({call: mockAppCall}),
  usePdsClient: () => ({
    did,
    assertDid: did,
    create: mockCreate,
    delete: mockDelete,
    call: mockPdsCall,
  }),
}))
function setup() {
  const client = new QueryClient({
    defaultOptions: {
      queries: {retry: false, gcTime: Infinity, structuralSharing: false},
      mutations: {retry: false, gcTime: Infinity},
    },
  })
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  const invalidate = jest.spyOn(client, 'invalidateQueries')
  const onSuccess = jest.fn(
    (..._args: unknown[]): unknown => new Promise<void>(() => {}),
  )
  const onError = jest.fn((_error: Error) => {})
  return {client, wrapper, invalidate, onSuccess, onError}
}
beforeEach(() => {
  mockAppCall.mockReset()
  mockPdsCall.mockReset()
  mockCreate.mockReset()
  mockDelete.mockReset()
})
const profile = (i: number) => ({
  did: `did:plc:actor${i}`,
  handle: `user${i}.test`,
})
const item = (subject: {did: string; handle: string}, rkey: string) => ({
  uri: `at://${did}/app.bsky.graph.listitem/${rkey}`,
  subject,
  cid,
  indexedAt: createdAt,
})

test.each([
  [{did, rkey: 'pack'}, packUri, key],
  [{uri: packUri}, packUri, key],
  [{uri: `https://bsky.app/starter-pack/${did}/pack`}, packUri, key],
  [
    {uri: 'https://bsky.app/not-a-pack'},
    null,
    ['starter-pack', undefined, undefined],
  ],
] as const)(
  'query normalizes %j and preserves raw SDK result',
  async (props, uri, expectedKey) => {
    const {client, wrapper} = setup()
    mockAppCall.mockResolvedValueOnce({starterPack: currentPack})
    const hook = renderHook(() => queries.useStarterPackQuery(props), {wrapper})
    await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
    expect(mockAppCall.mock.calls).toEqual([
      [app.bsky.graph.getStarterPack, {starterPack: uri}],
    ])
    expect(hook.result.current.data).toBe(currentPack)
    expect(client.getQueryData(expectedKey)).toBe(currentPack)
    hook.unmount()
    client.clear()
  },
)

test('disabled query uses native string interpolation on manual refetch and invalidates exact actor/rkey', async () => {
  const {client, wrapper, invalidate} = setup()
  mockAppCall.mockResolvedValue({starterPack: currentPack})
  const hook = renderHook(() => queries.useStarterPackQuery({}), {wrapper})
  expect(mockAppCall).not.toHaveBeenCalled()
  await act(async () => {
    await hook.result.current.refetch()
  })
  expect(mockAppCall).toHaveBeenLastCalledWith(app.bsky.graph.getStarterPack, {
    starterPack: 'at://undefined/app.bsky.graph.starterpack/undefined',
  })
  hook.unmount()
  await queries.invalidateStarterPack({queryClient: client, did, rkey: 'pack'})
  expect(invalidate).toHaveBeenLastCalledWith({queryKey: key})
  client.clear()
})

test('precache uses exact raw full view and reconstructs only schema-matched basic views with native open fields', () => {
  const {client} = setup()
  const symbol = Symbol('open SDK field')
  const full = {
    ...currentPack,
    [symbol]: 1,
  } as unknown as app.bsky.graph.defs.StarterPackView
  queries.precacheStarterPack(client, full)
  expect(client.getQueryData(key)).toBe(full)
  const basic = {
    ...currentPack,
    $type: 'app.bsky.graph.defs#starterPackViewBasic',
    record: {...packRecord, feeds: [feed, {uri: feed.uri}]},
    [symbol]: 2,
  } as unknown as app.bsky.graph.defs.StarterPackViewBasic
  expect(bsky.matches(app.bsky.graph.starterpack, basic.record)).toBe(true)
  expect(bsky.matches(app.bsky.feed.defs.generatorView, feed)).toBe(true)
  queries.precacheStarterPack(client, basic)
  const reconstructed =
    client.getQueryData<app.bsky.graph.defs.StarterPackView>(key)!
  expect(reconstructed).not.toBe(basic)
  expect(reconstructed.$type).toBe('app.bsky.graph.defs#starterPackView')
  expect(reconstructed.record).toBe(basic.record)
  expect(reconstructed.list).toEqual({
    uri: listUri,
    cid: '',
    name: 'Pack',
    purpose: 'app.bsky.graph.defs#referencelist',
  })
  expect(reconstructed.feeds).toEqual([feed])
  expect(reconstructed.feeds?.[0]).toBe(feed)
  expect(Reflect.get(reconstructed, symbol)).toBe(2)
  queries.precacheStarterPack(client, {
    ...basic,
    record: {...packRecord, list: 'invalid'},
  })
  expect(client.getQueryData(key)).toBe(reconstructed)
  queries.precacheStarterPack(client, {
    ...full,
    record: {$type: 'app.bsky.feed.post'},
  })
  expect(client.getQueryData(key)).toBe(reconstructed)
  client.clear()
})

test('create resolves description facets, forwards exact feed refs and awaits indexed pack before invalidation', async () => {
  const {client, wrapper, invalidate, onSuccess, onError} = setup()
  const profiles = [profile(1)] as unknown as bsky.profile.AnyProfileView[]
  mockCreate.mockResolvedValueOnce(listRef).mockResolvedValueOnce(recordRef)
  mockPdsCall.mockResolvedValue({})
  mockAppCall.mockResolvedValue({starterPack: currentPack})
  const hook = renderHook(
    () => queries.useCreateStarterPackMutation({onSuccess, onError}),
    {wrapper},
  )
  const description = 'Visit https://example.com'
  await act(async () => {
    expect(
      await hook.result.current.mutateAsync({
        name: 'New',
        description,
        profiles,
        feeds: [typedFeed],
      }),
    ).toBe(recordRef)
  })
  expect(mockCreate).toHaveBeenCalledTimes(2)
  const facets = [
    {
      index: {byteStart: 6, byteEnd: 25},
      features: [
        {$type: 'app.bsky.richtext.facet#link', uri: 'https://example.com'},
      ],
    },
  ]
  expect(mockCreate.mock.calls[0]).toEqual([
    app.bsky.graph.list,
    {
      name: 'New',
      description,
      descriptionFacets: facets,
      avatar: undefined,
      createdAt: expect.any(String),
      purpose: 'app.bsky.graph.defs#referencelist',
    },
  ])
  expect(mockCreate.mock.calls[1]).toEqual([
    app.bsky.graph.starterpack,
    {
      name: 'New',
      description,
      descriptionFacets: facets,
      list: listUri,
      feeds: [{uri: feed.uri}],
      createdAt: expect.any(String),
    },
  ])
  expect(mockAppCall).toHaveBeenLastCalledWith(app.bsky.graph.getStarterPack, {
    starterPack: packUri,
  })
  expect(invalidate.mock.calls).toEqual([
    [{queryKey: ['actor-starter-packs', did]}],
  ])
  expect(onSuccess.mock.calls).toEqual([[recordRef]])
  expect(onError).not.toHaveBeenCalled()
  hook.unmount()
  client.clear()
})

test('edit preserves own membership, orders 50-item delete/add batches and forwards full generator views unchanged', async () => {
  const {client, wrapper, invalidate, onSuccess, onError} = setup()
  const unchanged = profile(1)
  const removed = Array.from({length: 51}, (_, i) =>
    item(profile(i + 10), `remove${i}`),
  )
  const added = Array.from({length: 51}, (_, i) => profile(i + 100))
  const currentListItems = [
    item(creator, 'self'),
    item(unchanged, 'keep'),
    ...removed,
  ] as unknown as app.bsky.graph.defs.ListItemView[]
  const profiles = [
    unchanged,
    ...added,
  ] as unknown as bsky.profile.AnyProfileView[]
  const feeds = [typedFeed]
  mockPdsCall.mockResolvedValue({})
  mockAppCall.mockResolvedValue({starterPack: {...currentPack, cid: 'changed'}})
  const hook = renderHook(
    () => queries.useEditStarterPackMutation({onSuccess, onError}),
    {wrapper},
  )
  await act(async () => {
    await hook.result.current.mutateAsync({
      name: 'Edited',
      profiles,
      feeds,
      currentListItems,
      currentStarterPack: typedPack,
    })
  })
  expect(mockPdsCall).toHaveBeenCalledTimes(5)
  const writes = mockPdsCall.mock.calls.slice(0, 4).map(([method, value]) => {
    expect(method).toBe(com.atproto.repo.applyWrites)
    return (value as com.atproto.repo.applyWrites.$InputBody).writes
  })
  expect(writes.map(values => values.length)).toEqual([50, 1, 50, 1])
  expect(writes.slice(0, 2).flat()).toEqual(
    removed.map((_, i) => ({
      $type: 'com.atproto.repo.applyWrites#delete',
      collection: 'app.bsky.graph.listitem',
      rkey: `remove${i}`,
    })),
  )
  expect(writes.slice(2).flat()).toEqual(
    added.map(p => ({
      $type: 'com.atproto.repo.applyWrites#create',
      collection: 'app.bsky.graph.listitem',
      value: {
        $type: 'app.bsky.graph.listitem',
        subject: p.did,
        list: listUri,
        createdAt: expect.any(String),
      },
    })),
  )
  const put = mockPdsCall.mock.calls[4]
  expect(put).toEqual([
    com.atproto.repo.putRecord,
    {
      repo: did,
      collection: 'app.bsky.graph.starterpack',
      rkey: 'pack',
      record: {
        $type: 'app.bsky.graph.starterpack',
        name: 'Edited',
        description: undefined,
        descriptionFacets: undefined,
        list: listUri,
        feeds,
        createdAt,
        updatedAt: expect.any(String),
      },
    },
  ])
  expect((put[1] as {record: {feeds: unknown}}).record.feeds).toBe(feeds)
  expect(invalidate.mock.calls).toEqual([
    [{queryKey: ['actor-starter-packs', did]}],
    [{queryKey: ['list-members', listUri]}],
    [{queryKey: ['list-members-all', listUri]}],
    [{queryKey: key}],
  ])
  expect(onSuccess.mock.calls).toEqual([[]])
  expect(onError).not.toHaveBeenCalled()
  hook.unmount()
  client.clear()
})

test('invalid edit records and native write rejection stop without invalidation; delete polls until the missing pack and preserves write order', async () => {
  const {client, wrapper, invalidate, onSuccess, onError} = setup()
  const hook = renderHook(
    () => queries.useEditStarterPackMutation({onSuccess, onError}),
    {wrapper},
  )
  const props = {
    name: 'Edited',
    profiles: [],
    currentListItems: [],
    currentStarterPack: {...typedPack, record: {$type: 'app.bsky.feed.post'}},
  }
  await act(async () => {
    await expect(hook.result.current.mutateAsync(props)).rejects.toThrow(
      'Invalid Starter Pack',
    )
  })
  expect(mockPdsCall).not.toHaveBeenCalled()
  expect(invalidate).not.toHaveBeenCalled()
  hook.unmount()
  const remove = renderHook(
    () => queries.useDeleteStarterPackMutation({onSuccess, onError}),
    {wrapper},
  )
  const rejection = new Error('PDS delete failed')
  mockDelete.mockRejectedValueOnce(rejection)
  await act(async () => {
    await expect(
      remove.result.current.mutateAsync({listUri, rkey: 'pack'}),
    ).rejects.toBe(rejection)
  })
  expect(mockDelete).toHaveBeenCalledTimes(1)
  expect(onError).toHaveBeenLastCalledWith(rejection)
  expect(mockAppCall).not.toHaveBeenCalled()
  expect(invalidate).not.toHaveBeenCalled()
  mockDelete.mockReset().mockResolvedValue(undefined)
  mockAppCall.mockRejectedValueOnce(new Error('not found'))
  await act(async () => {
    await remove.result.current.mutateAsync({listUri, rkey: 'pack'})
  })
  expect(mockDelete.mock.calls).toEqual([
    [app.bsky.graph.list, {repo: did, rkey: 'list'}],
    [app.bsky.graph.starterpack, {repo: did, rkey: 'pack'}],
  ])
  expect(mockAppCall.mock.calls).toEqual([
    [app.bsky.graph.getStarterPack, {starterPack: packUri}],
  ])
  expect(invalidate.mock.calls).toEqual([
    [{queryKey: ['list-members', listUri]}],
    [{queryKey: ['list-members-all', listUri]}],
    [{queryKey: ['actor-starter-packs', did]}],
    [{queryKey: key}],
  ])
  expect(onSuccess.mock.calls).toEqual([[]])
  remove.unmount()
  client.clear()
})

test('opt-out retains pending and indexed viewer state, native open fields, exact invalidation and ignored callback return', async () => {
  const {client, wrapper, invalidate, onSuccess, onError} = setup()
  const symbol = Symbol('open cache field')
  const indexed = `at://${did}/app.bsky.graph.referencelistoptout/indexed`
  const created = `at://${did}/app.bsky.graph.referencelistoptout/created`
  const full = {
    ...currentPack,
    [symbol]: 1,
    list: {
      ...currentPack.list,
      [symbol]: 2,
      viewer: {[symbol]: 3, muted: true},
    },
  } as unknown as app.bsky.graph.defs.StarterPackView
  client.setQueryData(key, full)
  let finish: (value: unknown) => void = () => {}
  mockCreate.mockReturnValueOnce(
    new Promise(resolve => {
      finish = resolve
    }),
  )
  mockAppCall.mockResolvedValueOnce({
    starterPack: {
      ...currentPack,
      list: {...currentPack.list, viewer: {referenceListOptOut: indexed}},
    },
  })
  const hook = renderHook(
    () =>
      queries.useReferenceListOptOutMutation({
        starterPack: full,
        onSuccess,
        onError,
      }),
    {wrapper},
  )
  let pending: Promise<unknown> = Promise.resolve()
  await act(async () => {
    pending = hook.result.current.mutateAsync({})
    await Promise.resolve()
  })
  await waitFor(() =>
    expect(
      client.getQueryData<app.bsky.graph.defs.StarterPackView>(key)?.list
        ?.viewer?.referenceListOptOut,
    ).toBe(`at://${did}/app.bsky.graph.referencelistoptout/pending`),
  )
  expect(mockAppCall).not.toHaveBeenCalled()
  expect(onSuccess).not.toHaveBeenCalled()
  await act(async () => {
    finish({uri: created})
    expect(await pending).toEqual({
      referenceListOptOut: indexed,
      didObserveRequestedState: true,
    })
  })
  const updated = client.getQueryData<app.bsky.graph.defs.StarterPackView>(key)!
  expect(updated.list?.viewer).toEqual({
    [symbol]: 3,
    muted: true,
    referenceListOptOut: indexed,
  })
  expect(Reflect.get(updated, symbol)).toBe(1)
  expect(Reflect.get(updated.list!, symbol)).toBe(2)
  expect(onSuccess.mock.calls).toEqual([['optOut']])
  expect(onError).not.toHaveBeenCalled()
  expect(invalidate.mock.calls).toEqual([
    [{queryKey: ['list-members', listUri]}],
    [{queryKey: ['list-members-all', listUri]}],
    [{queryKey: key, refetchType: 'active'}],
  ])
  hook.unmount()
  client.clear()
})
