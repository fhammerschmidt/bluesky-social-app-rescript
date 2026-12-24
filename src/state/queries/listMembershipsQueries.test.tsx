import {type PropsWithChildren} from 'react'
import {type AtUriString} from '@atproto/syntax'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import {app} from '#/lexicons'
import * as membership from './listMembershipsQueries'

const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const actor = 'did:plc:viewerabcdefghijklmnopqr'
const listUri = `at://${did}/app.bsky.graph.list/list`
const membershipUri = `at://${did}/app.bsky.graph.listitem/added` as AtUriString
const creator = {did, handle: 'creator.test'},
  subject = {did: actor, handle: 'viewer.test'},
  other = {did: 'did:plc:other', handle: 'other.test'}
const result = {uri: membershipUri, cid: 'cid'}
let mockAccount: {did: string} | undefined = {did}
const mockCreate = jest.fn(
  (_schema: unknown, _record: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockDelete = jest.fn(
  (_schema: unknown, _params: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  usePdsClient: () => ({create: mockCreate, delete: mockDelete}),
}))
jest.mock('#/state/queries/actorStarterPacksQueries', () => ({
  RQKEY_WITH_MEMBERSHIP: (did: string) => [
    'actor-starter-packs-with-membership',
    did,
  ],
}))
const key = ['actor-starter-packs-with-membership', actor]
const symbol = Symbol('open SDK record')
type Sample = {uri: string; subject: object}
type Entry = {
  starterPack: {
    list: {uri: string; listItemCount?: number | null}
    listItemsSample?: Sample[] | null
  }
  listItem?: Sample
}
type Cache = {pages: Array<{starterPacksWithMembership: Entry[]}>}
const oldSample = {uri: 'old-membership', subject},
  otherSample = {uri: 'other-membership', subject: other}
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
  return {client, wrapper, invalidate}
}
function fixture(
  count: number | null | undefined,
  sample: Sample[] | null | undefined,
) {
  const matching = {
    starterPack: {
      creator,
      list: {uri: listUri, listItemCount: count, [symbol]: 3},
      listItemsSample: sample,
      [symbol]: 2,
    },
    listItem: oldSample,
    [symbol]: 1,
  }
  const unrelated = {
    starterPack: {
      creator,
      list: {uri: `${listUri}-other`, listItemCount: 5},
      listItemsSample: [otherSample],
    },
    listItem: otherSample,
  }
  return {
    data: {
      pages: [{starterPacksWithMembership: [matching, unrelated], [symbol]: 4}],
      [symbol]: 5,
    },
    unrelated,
  }
}
beforeEach(() => {
  jest.useFakeTimers()
  jest.clearAllMocks()
  mockCreate.mockReset()
  mockDelete.mockReset()
  mockAccount = {did}
})
afterEach(() => {
  jest.useRealTimers()
})

test('add schedules delayed list invalidation, preserves distinct native sample/listItem and open SDK fields', async () => {
  const {client, wrapper, invalidate} = setup()
  const {data, unrelated} = fixture(null, [oldSample, otherSample])
  client.setQueryData(key, data)
  mockCreate.mockResolvedValue(result)
  const onSuccess = jest.fn(
    (_data: {uri: AtUriString; cid: string}): unknown =>
      new Promise<void>(() => {}),
  )
  const onError = jest.fn((_error: Error) => {})
  const hook = renderHook(
    () =>
      membership.useListMembershipAddMutation({
        subject: subject as app.bsky.actor.defs.ProfileView,
        onSuccess,
        onError,
      }),
    {wrapper},
  )
  await act(async () => {
    expect(
      await hook.result.current.mutateAsync({listUri, actorDid: actor}),
    ).toBe(result)
  })
  expect(mockCreate.mock.lastCall).toEqual([
    app.bsky.graph.listitem,
    {subject: actor, list: listUri, createdAt: expect.any(String)},
  ])
  expect(onSuccess.mock.calls).toEqual([[result]])
  expect(onError).not.toHaveBeenCalled()
  expect(invalidate).not.toHaveBeenCalled()
  const cache = client.getQueryData<Cache>(key)!
  const changed = cache.pages[0].starterPacksWithMembership[0]
  expect(changed.starterPack.list.listItemCount).toBe(1)
  expect(changed.starterPack.listItemsSample).toEqual([
    {uri: membershipUri, subject},
    otherSample,
  ])
  expect(changed.starterPack.listItemsSample![1]).toBe(otherSample)
  expect(changed.listItem?.subject).toBe(subject)
  expect(changed.starterPack.listItemsSample![0]).not.toBe(changed.listItem)
  expect(cache.pages[0].starterPacksWithMembership[1]).toBe(unrelated)
  expect(Reflect.get(changed, symbol)).toBe(1)
  expect(Reflect.get(changed.starterPack, symbol)).toBe(2)
  expect(Reflect.get(changed.starterPack.list, symbol)).toBe(3)
  expect(Reflect.get(cache.pages[0], symbol)).toBe(4)
  expect(Reflect.get(cache, symbol)).toBe(5)
  act(() => jest.advanceTimersByTime(999))
  expect(invalidate).not.toHaveBeenCalled()
  act(() => jest.advanceTimersByTime(1))
  expect(invalidate.mock.calls).toEqual([
    [{queryKey: ['list-members', listUri]}],
    [{queryKey: ['list-members-all', listUri]}],
  ])
  hook.unmount()
  client.clear()
})

test.each([
  [undefined, null],
  [0, [oldSample, otherSample]],
  [3, [oldSample, otherSample]],
] as const)(
  'remove retains original count/fallback, sample nullish handling and one undefined callback argument: %p',
  async (count, samples) => {
    const {client, wrapper, invalidate} = setup()
    const {data, unrelated} = fixture(
      count,
      samples === null ? null : [...samples],
    )
    client.setQueryData(key, data)
    mockDelete.mockResolvedValue(undefined)
    const onSuccess = jest.fn(
      (_data: void): unknown => new Promise<void>(() => {}),
    )
    const hook = renderHook(
      () => membership.useListMembershipRemoveMutation({onSuccess}),
      {wrapper},
    )
    await act(async () => {
      await hook.result.current.mutateAsync({
        listUri,
        actorDid: actor,
        membershipUri,
      })
    })
    expect(mockDelete.mock.lastCall).toEqual([
      app.bsky.graph.listitem,
      {repo: did, rkey: 'added'},
    ])
    expect(onSuccess.mock.calls).toEqual([[undefined]])
    const cache = client.getQueryData<Cache>(key)!
    const changed = cache.pages[0].starterPacksWithMembership[0]
    expect(changed.starterPack.list.listItemCount).toBe(
      Math.max(0, (count ?? 1) - 1),
    )
    expect(changed.starterPack.listItemsSample).toEqual(
      samples === null ? undefined : [otherSample],
    )
    expect(changed).toHaveProperty('listItem', undefined)
    expect(cache.pages[0].starterPacksWithMembership[1]).toBe(unrelated)
    expect(invalidate).not.toHaveBeenCalled()
    act(() => jest.advanceTimersByTime(1000))
    expect(invalidate.mock.calls).toEqual([
      [{queryKey: ['list-members', listUri]}],
      [{queryKey: ['list-members-all', listUri]}],
    ])
    hook.unmount()
    client.clear()
  },
)

test('add without subject does not update starter cache; raw errors and signed-out failure schedule no invalidation', async () => {
  const {client, wrapper, invalidate} = setup()
  const {data} = fixture(4, undefined)
  client.setQueryData(key, data)
  mockCreate.mockResolvedValue(result)
  const hook = renderHook(() => membership.useListMembershipAddMutation(), {
    wrapper,
  })
  await act(async () => {
    await hook.result.current.mutateAsync({listUri, actorDid: actor})
  })
  expect(client.getQueryData(key)).toBe(data)
  act(() => jest.advanceTimersByTime(1000))
  expect(invalidate).toHaveBeenCalledTimes(2)
  hook.unmount()
  invalidate.mockClear()
  const error = new Error('PDS failed')
  mockCreate.mockRejectedValueOnce(error)
  const onError = jest.fn((_error: Error) => {})
  const failed = renderHook(
    () => membership.useListMembershipAddMutation({onError}),
    {wrapper},
  )
  await act(async () => {
    await expect(
      failed.result.current.mutateAsync({listUri, actorDid: actor}),
    ).rejects.toBe(error)
  })
  expect(onError.mock.calls).toEqual([
    [
      error,
      {listUri, actorDid: actor},
      undefined,
      expect.objectContaining({client}),
    ],
  ])
  act(() => jest.advanceTimersByTime(1000))
  expect(invalidate).not.toHaveBeenCalled()
  failed.unmount()
  mockAccount = undefined
  const loggedOut = renderHook(
    () => membership.useListMembershipRemoveMutation(),
    {wrapper},
  )
  await act(async () => {
    await expect(
      loggedOut.result.current.mutateAsync({
        listUri,
        actorDid: actor,
        membershipUri,
      }),
    ).rejects.toThrow('Not signed in')
  })
  expect(mockDelete).not.toHaveBeenCalled()
  loggedOut.unmount()
  client.clear()
})
