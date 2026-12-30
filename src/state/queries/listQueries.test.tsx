import {type PropsWithChildren} from 'react'
import {
  blockActorList,
  muteActorList,
  unblockActorList,
  unmuteActorList,
} from '@bsky/sdk'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {app, com} from '#/lexicons'
import * as lists from './listQueries'

const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const uri = `at://${did}/app.bsky.graph.list/list`
const optOut = `at://${did}/app.bsky.graph.referencelistoptout/created`
const observedOptOut = `at://${did}/app.bsky.graph.referencelistoptout/observed`
const symbol = Symbol('open SDK field')
const baseView = {
  uri,
  cid: 'cid',
  name: 'list',
  creator: {did, handle: 'creator.test'},
  viewer: {muted: false, [symbol]: 2},
  [symbol]: 1,
} as unknown as app.bsky.graph.defs.ListView
const blob = {
  ref: {toString: () => 'blob-cid'},
  mimeType: 'image/png',
  size: 10,
}
const writeResult = {uri, cid: 'cid'}
let mockAccount: {did: string} | undefined = {did}
const mockAppCall = jest.fn(
  (_method: unknown, _params: Record<string, unknown>): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockPdsCall = jest.fn(
  (_method: unknown, _params: Record<string, unknown>): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockCreate = jest.fn(
  (_schema: unknown, _record: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockDelete = jest.fn(
  (_schema: unknown, _params: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockGet = jest.fn((_schema: unknown, _params: object): Promise<unknown> =>
  Promise.resolve(undefined),
)
const mockList = jest.fn(
  (_schema: unknown, _params: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockUpload = jest.fn(
  (_client: object, _path: string, _mime?: string): Promise<unknown> =>
    Promise.resolve({blob}),
)
const mockPds = {
  assertDid: did,
  call: mockPdsCall,
  create: mockCreate,
  delete: mockDelete,
  get: mockGet,
  list: mockList,
}
// Exercise the actual migration's polling predicates and raw error arguments
// without waiting for the independently tested native until retry timers.
const mockUntil = jest.fn(
  async (
    _times: number,
    _delay: number,
    cond: (value: unknown, error: unknown) => boolean,
    fn: () => Promise<unknown>,
  ) => {
    try {
      const value = await fn()
      return cond(value, undefined)
    } catch (error) {
      return cond(undefined, error)
    }
  },
)
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  useAppviewClient: () => ({call: mockAppCall}),
  usePdsClient: () => mockPds,
}))
jest.mock('#/lib/api/UploadBlob', () => ({
  uploadBlob: (client: object, path: string, mime?: string) =>
    mockUpload(client, path, mime),
}))
jest.mock('#/lib/async/until', () => ({
  until: (
    times: number,
    delay: number,
    cond: (value: unknown, error: unknown) => boolean,
    fn: () => Promise<unknown>,
  ) => mockUntil(times, delay, cond, fn),
}))
jest.mock('#/state/queries/feedQueries', () => ({
  FEED_INFO_RQKEY_ROOT: 'feed-info',
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: jest.fn(),
}))

function setup(structuralSharing = true) {
  const client = new QueryClient({
    defaultOptions: {
      queries: {retry: false, gcTime: Infinity, structuralSharing},
      mutations: {retry: false, gcTime: Infinity},
    },
  })
  const invalidations = jest.spyOn(client, 'invalidateQueries')
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  return {client, wrapper, invalidations}
}
beforeEach(() => {
  jest.clearAllMocks()
  mockAccount = {did}
  mockAppCall.mockReset()
  mockPdsCall.mockReset()
  mockCreate.mockReset()
  mockDelete.mockReset()
  mockGet.mockReset()
  mockList.mockReset()
  mockUpload.mockReset()
  mockUpload.mockResolvedValue({blob})
})

test('list query is disabled without URI and retains the actual SDK object/cache key', async () => {
  const {client, wrapper} = setup()
  mockAppCall.mockResolvedValue({list: baseView})
  const hook = renderHook(
    (input: {uri?: string}) => lists.useListQuery(input.uri),
    {wrapper, initialProps: {}},
  )
  expect(mockAppCall).not.toHaveBeenCalled()
  expect(hook.result.current.fetchStatus).toBe('idle')
  hook.rerender({uri})
  await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
  expect(mockAppCall.mock.calls[0]).toEqual([
    app.bsky.graph.getList,
    {list: uri, limit: 1},
  ])
  expect(hook.result.current.data).toBe(baseView)
  expect(client.getQueryData(lists.RQKEY(uri))).toBe(baseView)
  hook.unmount()
  client.clear()
})

test.each([true, false])(
  'opt-out optimistic state and native callback ordering preserve original observer semantics: structural sharing %s',
  async structuralSharing => {
    const {client, wrapper, invalidations} = setup(structuralSharing)
    mockUntil.mockImplementationOnce(async (_times, _delay, cond, fn) => {
      const wrapper = fn()
      // The original opt-out polling callback is async: it adopts the native
      // SDK promise rather than handing it to until unchanged.
      expect(wrapper).not.toBe(mockAppCall.mock.results.at(-1)?.value)
      return cond(await wrapper, undefined)
    })
    client.setQueryData(lists.RQKEY(uri), baseView)
    let resolveCreate!: (value: unknown) => void
    mockCreate.mockImplementationOnce(
      () =>
        new Promise(resolve => {
          resolveCreate = resolve
        }),
    )
    mockAppCall.mockResolvedValue({
      list: {...baseView, viewer: {referenceListOptOut: observedOptOut}},
    })
    // The TS onSuccess callback is void; a runtime returned Promise must remain ignored.
    const onSuccess = jest.fn(
      (_action: 'optOut' | 'undo'): unknown => new Promise<void>(() => {}),
    )
    const hook = renderHook(
      () =>
        lists.useReferenceListOptOutMutation({
          list: baseView,
          onSuccess,
          onError: jest.fn(),
        }),
      {wrapper},
    )
    let pending!: Promise<unknown>
    await act(async () => {
      pending = hook.result.current.mutateAsync({})
      await Promise.resolve()
    })
    await waitFor(() => expect(mockCreate).toHaveBeenCalledTimes(1))
    const optimistic = client.getQueryData<app.bsky.graph.defs.ListView>(
      lists.RQKEY(uri),
    )!
    expect(optimistic.viewer?.referenceListOptOut).toBe(
      `at://${did}/app.bsky.graph.referencelistoptout/pending`,
    )
    // TanStack structural sharing drops symbols itself; the raw updater preserves them.
    expect(Reflect.get(optimistic, symbol)).toBe(
      structuralSharing ? undefined : 1,
    )
    expect(Reflect.get(optimistic.viewer!, symbol)).toBe(
      structuralSharing ? undefined : 2,
    )
    await act(async () => {
      resolveCreate({uri: optOut})
      await pending
    })
    expect(onSuccess).toHaveBeenCalledWith('optOut')
    expect(
      client.getQueryData<app.bsky.graph.defs.ListView>(lists.RQKEY(uri))
        ?.viewer?.referenceListOptOut,
    ).toBe(observedOptOut)
    expect(invalidations).toHaveBeenCalledWith({
      queryKey: lists.RQKEY(uri),
      refetchType: 'active',
    })
    expect(mockUntil.mock.calls[0].slice(0, 2)).toEqual([5, 1000])
    hook.unmount()
    client.clear()
  },
)

test('opt-out rollback and undo preserve raw rejection and native record key', async () => {
  const {client, wrapper, invalidations} = setup()
  const initial = {...baseView, viewer: {referenceListOptOut: optOut}}
  client.setQueryData(lists.RQKEY(uri), initial)
  const error = new Error('delete failed')
  mockDelete.mockRejectedValueOnce(error)
  const onError = jest.fn((_error: Error) => {}),
    onSuccess = jest.fn((_action: 'optOut' | 'undo') => {})
  const hook = renderHook(
    () =>
      lists.useReferenceListOptOutMutation({
        list: baseView,
        onSuccess,
        onError,
      }),
    {wrapper},
  )
  await act(async () => {
    await expect(
      hook.result.current.mutateAsync({referenceListOptOut: optOut}),
    ).rejects.toBe(error)
  })
  expect(onError).toHaveBeenCalledWith(error)
  expect(onSuccess).not.toHaveBeenCalled()
  expect(client.getQueryData(lists.RQKEY(uri))).toMatchObject({
    uri,
    viewer: {referenceListOptOut: optOut},
  })
  mockDelete.mockResolvedValueOnce(undefined)
  mockAppCall.mockResolvedValue({list: {...baseView, viewer: {}}})
  await act(async () => {
    await hook.result.current.mutateAsync({referenceListOptOut: optOut})
  })
  expect(mockDelete.mock.lastCall).toEqual([
    app.bsky.graph.referencelistoptout,
    {repo: did, rkey: 'created'},
  ])
  expect(onSuccess).toHaveBeenCalledWith('undo')
  expect(
    client.getQueryData<app.bsky.graph.defs.ListView>(lists.RQKEY(uri))?.viewer
      ?.referenceListOptOut,
  ).toBeUndefined()
  expect(invalidations).toHaveBeenCalledWith({
    queryKey: lists.RQKEY(uri),
    refetchType: 'active',
  })
  hook.unmount()
  client.clear()
})

const image = {
  path: 'file:///fixture.png',
  mime: 'image/png',
  width: 10,
  height: 10,
}
const create = {
  purpose: 'app.bsky.graph.defs#curatelist',
  name: 'new',
  description: 'desc',
  descriptionFacets: undefined,
  avatar: image,
}
test('create validates account/purpose and forwards uploaded blob and native result', async () => {
  const {client, wrapper, invalidations} = setup()
  mockCreate.mockResolvedValue(writeResult)
  mockAppCall.mockResolvedValue({list: baseView})
  let hook = renderHook(() => lists.useListCreateMutation(), {wrapper})
  mockAccount = undefined
  hook.rerender({})
  await act(async () => {
    await expect(hook.result.current.mutateAsync(create)).rejects.toThrow(
      'Not signed in',
    )
  })
  expect(mockCreate).not.toHaveBeenCalled()
  mockAccount = {did}
  hook.rerender({})
  await act(async () => {
    await expect(
      hook.result.current.mutateAsync({...create, purpose: 'invalid'}),
    ).rejects.toThrow('Invalid list purpose')
  })
  expect(mockCreate).not.toHaveBeenCalled()
  await act(async () => {
    expect(await hook.result.current.mutateAsync(create)).toBe(writeResult)
  })
  expect(mockUpload).toHaveBeenCalledWith(mockPds, image.path, image.mime)
  const record = mockCreate.mock.lastCall![1]
  expect(record).toMatchObject({
    purpose: create.purpose,
    name: create.name,
    description: create.description,
    descriptionFacets: undefined,
    avatar: blob,
    createdAt: expect.any(String),
  })
  expect(Reflect.get(record, 'avatar')).toBe(blob)
  expect(mockCreate.mock.lastCall![0]).toBe(app.bsky.graph.list)
  expect(invalidations).toHaveBeenCalledWith({queryKey: ['my-lists']})
  expect(invalidations).toHaveBeenCalledWith({queryKey: ['profile-lists', did]})
  hook.unmount()
  client.clear()
})

test.each([null, undefined, image])(
  'metadata updates preserve native record identity and avatar semantics: %p',
  async avatar => {
    const {client, wrapper, invalidations} = setup()
    const oldBlob = {old: true}
    const record = {
      purpose: create.purpose,
      name: 'old',
      description: 'old',
      avatar: oldBlob,
      [symbol]: 42,
    }
    mockGet.mockResolvedValue({value: record})
    mockPdsCall.mockResolvedValue(writeResult)
    mockAppCall.mockResolvedValue({
      list: {...baseView, name: 'edited', description: 'updated'},
    })
    const hook = renderHook(() => lists.useListMetadataMutation(), {wrapper})
    await act(async () => {
      expect(
        await hook.result.current.mutateAsync({
          uri,
          name: 'edited',
          description: 'updated',
          descriptionFacets: undefined,
          avatar,
        }),
      ).toBe(writeResult)
    })
    expect(mockGet.mock.lastCall).toEqual([
      app.bsky.graph.list,
      {repo: did, rkey: 'list'},
    ])
    expect(mockPdsCall.mock.lastCall![0]).toBe(com.atproto.repo.putRecord)
    expect(mockPdsCall.mock.lastCall![1].record).toBe(record)
    expect(record).toMatchObject({
      name: 'edited',
      description: 'updated',
      [symbol]: 42,
    })
    expect(record.avatar).toBe(
      avatar === null ? undefined : avatar === undefined ? oldBlob : blob,
    )
    expect(invalidations).toHaveBeenCalledWith({queryKey: lists.RQKEY(uri)})
    expect(invalidations).toHaveBeenCalledWith({queryKey: ['feed-info']})
    hook.unmount()
    client.clear()
  },
)

test('delete collects matching listitems in page order and sends exact 10-record chunks', async () => {
  const {client, wrapper} = setup()
  const items = Array.from({length: 11}, (_, i) => ({
    uri: `at://${did}/app.bsky.graph.listitem/i${i}`,
    value: {list: uri},
  }))
  mockList
    .mockResolvedValueOnce({
      records: [
        ...items.slice(0, 8),
        {
          uri: `at://${did}/app.bsky.graph.listitem/other`,
          value: {list: 'other'},
        },
      ],
      cursor: 'next',
    })
    .mockResolvedValueOnce({records: items.slice(8)})
  mockPdsCall.mockResolvedValue(undefined)
  mockAppCall.mockRejectedValue(new Error('list missing'))
  const hook = renderHook(() => lists.useListDeleteMutation(), {wrapper})
  await act(async () => {
    await hook.result.current.mutateAsync({uri})
  })
  expect(mockList.mock.calls).toEqual([
    [app.bsky.graph.listitem, {repo: did, cursor: undefined, limit: 100}],
    [app.bsky.graph.listitem, {repo: did, cursor: 'next', limit: 100}],
  ])
  const writes = items.map((_, i) => ({
    $type: 'com.atproto.repo.applyWrites#delete',
    collection: 'app.bsky.graph.listitem',
    rkey: `i${i}`,
  }))
  expect(mockPdsCall.mock.calls).toEqual([
    [com.atproto.repo.applyWrites, {repo: did, writes: writes.slice(0, 10)}],
    [
      com.atproto.repo.applyWrites,
      {
        repo: did,
        writes: [
          writes[10],
          {
            $type: 'com.atproto.repo.applyWrites#delete',
            collection: 'app.bsky.graph.list',
            rkey: 'list',
          },
        ],
      },
    ],
  ])
  expect(mockAppCall).toHaveBeenCalledWith(app.bsky.graph.getList, {
    list: uri,
    limit: 1,
  })
  hook.unmount()
  client.clear()
})

test.each([false, true])(
  'mute/block use the correct SDK procedure and observed viewer state: %s',
  async enabled => {
    const {client, wrapper, invalidations} = setup()
    mockAppCall.mockResolvedValue({
      list: {
        ...baseView,
        viewer: {muted: enabled, blocked: enabled ? 'blocked' : undefined},
      },
    })
    mockPdsCall.mockResolvedValue(undefined)
    const mute = renderHook(() => lists.useListMuteMutation(), {wrapper})
    const block = renderHook(() => lists.useListBlockMutation(), {wrapper})
    await act(async () => {
      await mute.result.current.mutateAsync({uri, mute: enabled})
      await block.result.current.mutateAsync({uri, block: enabled})
    })
    expect(mockAppCall.mock.calls[0]).toEqual([
      enabled ? muteActorList : unmuteActorList,
      {list: uri},
    ])
    expect(mockPdsCall.mock.calls[0]).toEqual([
      enabled ? blockActorList : unblockActorList,
      {list: uri},
    ])
    expect(invalidations).toHaveBeenCalledWith({queryKey: lists.RQKEY(uri)})
    expect(mockUntil.mock.calls).toHaveLength(2)
    mute.unmount()
    block.unmount()
    client.clear()
  },
)
