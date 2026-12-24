import {type PropsWithChildren} from 'react'
import {type Client} from '@atproto/lex'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import {messages} from '#/locale/locales/en/messages'
import {app, com} from '#/lexicons'
import type * as bsky from '#/types/bsky'
import * as generation from './generateStarterPack'

const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const list = {uri: `at://${did}/app.bsky.graph.list/list`, cid: 'list-cid'}
const pack = {
  uri: `at://${did}/app.bsky.graph.starterpack/pack`,
  cid: 'pack-cid',
}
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
jest.mock('#/state/session', () => ({
  useAppviewClient: () => ({call: mockAppCall}),
  usePdsClient: () => ({assertDid: did, create: mockCreate, call: mockPdsCall}),
}))
const profile = (i: number, following = true) => ({
  did: `did:plc:${i}`,
  handle: `user${i}.test`,
  viewer: {following: following ? 'at://follow' : undefined},
})
const setup = () => {
  const client = new QueryClient({
    defaultOptions: {mutations: {retry: false, gcTime: Infinity}},
  })
  const wrapper = ({children}: PropsWithChildren) => (
    <I18nProvider i18n={i18n}>
      <QueryClientProvider client={client}>{children}</QueryClientProvider>
    </I18nProvider>
  )
  const onSuccess = jest.fn(
    (_data: {uri: string; cid: string}): unknown => new Promise<void>(() => {}),
  )
  const onError = jest.fn((_error: Error) => {})
  const hook = renderHook(
    () => generation.useGenerateStarterPackMutation({onSuccess, onError}),
    {wrapper},
  )
  return {client, hook, onSuccess, onError}
}
beforeEach(() => {
  jest.useFakeTimers({now: new Date('2026-01-02T03:04:05.000Z')})
  mockAppCall.mockReset()
  mockPdsCall.mockReset()
  mockCreate.mockReset()
  i18n.loadAndActivate({locale: 'en', messages})
})
afterEach(() => jest.useRealTimers())

test('generation gathers profile and followed actors concurrently, creates exact records and waits for appview before notifying success', async () => {
  let finishProfile: (value: unknown) => void = () => {}
  const profilePromise = new Promise(resolve => {
    finishProfile = resolve
  })
  const followed = Array.from({length: 7}, (_, i) => profile(i))
  mockAppCall
    .mockReturnValueOnce(profilePromise)
    .mockResolvedValueOnce({
      actors: [...followed, profile(9, false), {did: 'no-viewer'}],
    })
    .mockResolvedValueOnce({starterPack: {uri: undefined}})
    .mockResolvedValueOnce({starterPack: {uri: pack.uri}})
  mockCreate.mockResolvedValueOnce(list).mockResolvedValueOnce(pack)
  mockPdsCall.mockResolvedValue({})
  const {client, hook, onSuccess, onError} = setup()
  let pending: Promise<unknown> = Promise.resolve()
  await act(async () => {
    pending = hook.result.current.mutateAsync()
    await jest.advanceTimersByTimeAsync(0)
  })
  expect(mockAppCall.mock.calls).toEqual([
    [app.bsky.actor.getProfile, {actor: did}],
    [app.bsky.actor.searchActors, {q: '*', limit: 49}],
  ])
  expect(mockCreate).not.toHaveBeenCalled()
  await act(async () => {
    finishProfile({did, handle: 'User.Test', displayName: ''})
    await jest.advanceTimersByTimeAsync(0)
  })
  expect(mockCreate.mock.calls).toEqual([
    [
      app.bsky.graph.list,
      {
        name: "@\u202Auser.test\u202C's Starter Pack",
        description: undefined,
        descriptionFacets: undefined,
        avatar: undefined,
        createdAt: '2026-01-02T03:04:05.000Z',
        purpose: 'app.bsky.graph.defs#referencelist',
      },
    ],
    [
      app.bsky.graph.starterpack,
      {
        name: "@\u202Auser.test\u202C's Starter Pack",
        list: list.uri,
        createdAt: '2026-01-02T03:04:05.000Z',
      },
    ],
  ])
  expect(mockPdsCall.mock.calls).toEqual([
    [
      com.atproto.repo.applyWrites,
      {
        repo: did,
        writes: followed.map(p => ({
          $type: 'com.atproto.repo.applyWrites#create',
          collection: 'app.bsky.graph.listitem',
          value: {
            $type: 'app.bsky.graph.listitem',
            subject: p.did,
            list: list.uri,
            createdAt: '2026-01-02T03:04:05.000Z',
          },
        })),
      },
    ],
  ])
  expect(mockAppCall).toHaveBeenLastCalledWith(app.bsky.graph.getStarterPack, {
    starterPack: pack.uri,
  })
  expect(onSuccess).not.toHaveBeenCalled()
  await act(async () => {
    await jest.advanceTimersByTimeAsync(1000)
    expect(await pending).toBe(pack)
  })
  expect(onSuccess.mock.calls).toEqual([[pack]])
  expect(onError).not.toHaveBeenCalled()
  expect(mockAppCall).toHaveBeenCalledTimes(4)
  hook.unmount()
  client.clear()
})

test.each([
  ['missing profile', undefined, 7, 'ERROR_DATA'],
  [
    'insufficient followers',
    {did, handle: 'user.test'},
    6,
    'NOT_ENOUGH_FOLLOWERS',
  ],
] as const)(
  '%s performs no writes and reports the same error',
  async (_title, account, count, message) => {
    mockAppCall.mockResolvedValueOnce(account).mockResolvedValueOnce({
      actors: Array.from({length: count}, (_, i) => profile(i)),
    })
    const {client, hook, onError, onSuccess} = setup()
    await act(async () => {
      await expect(hook.result.current.mutateAsync()).rejects.toThrow(message)
    })
    expect(mockCreate).not.toHaveBeenCalled()
    expect(mockPdsCall).not.toHaveBeenCalled()
    expect(onSuccess).not.toHaveBeenCalled()
    expect(onError.mock.calls).toEqual([[expect.objectContaining({message})]])
    hook.unmount()
    client.clear()
  },
)

test('list creation forwards optional metadata, keeps raw response identity, and stops after a rejected write', async () => {
  const client = {
    assertDid: did,
    call: mockPdsCall,
    create: mockCreate,
  } as unknown as Client
  const profiles = Array.from({length: 401}, (_, i) =>
    profile(i),
  ) as unknown as bsky.profile.AnyProfileView[]
  await expect(
    generation.createStarterPackList({name: 'empty', profiles: [], client}),
  ).rejects.toThrow('No profiles given')
  expect(mockCreate).not.toHaveBeenCalled()
  mockCreate.mockResolvedValueOnce(undefined)
  await expect(
    generation.createStarterPackList({name: 'missing', profiles, client}),
  ).rejects.toThrow('List creation failed')
  expect(mockPdsCall).not.toHaveBeenCalled()
  const rejection = new Error('write failed')
  mockCreate.mockResolvedValueOnce(list)
  mockPdsCall.mockResolvedValueOnce({}).mockRejectedValueOnce(rejection)
  await expect(
    generation.createStarterPackList({
      name: 'failed',
      description: 'desc',
      descriptionFacets: [],
      profiles,
      client,
    }),
  ).rejects.toBe(rejection)
  expect(mockCreate).toHaveBeenLastCalledWith(app.bsky.graph.list, {
    name: 'failed',
    description: 'desc',
    descriptionFacets: [],
    avatar: undefined,
    createdAt: '2026-01-02T03:04:05.000Z',
    purpose: 'app.bsky.graph.defs#referencelist',
  })
  expect(mockPdsCall).toHaveBeenCalledTimes(2)
  mockPdsCall.mockReset().mockResolvedValue({})
  mockCreate.mockResolvedValueOnce(list)
  expect(
    await generation.createStarterPackList({name: 'success', profiles, client}),
  ).toBe(list)
  expect(mockPdsCall).toHaveBeenCalledTimes(3)
})
