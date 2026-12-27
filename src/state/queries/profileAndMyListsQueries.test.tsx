import {type PropsWithChildren} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {renderHook, waitFor} from '@testing-library/react-native'

import {app} from '#/lexicons'
import * as mine from './myListsQueries'
import * as profile from './profileListsQueries'
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const curator = 'app.bsky.graph.defs#curatelist',
  moderation = 'app.bsky.graph.defs#modlist'
const makeList = (key: string, purpose: string) => ({
  uri: `at://${did}/app.bsky.graph.list/${key}`,
  purpose,
  name: key,
})
const curate = makeList('curate', curator),
  mod = makeList('mod', moderation),
  muted = makeList('muted', moderation),
  blocked = makeList('blocked', moderation),
  extra = makeList('extra', curator)
const mockCall = jest.fn(
  (_method: unknown, _params: Record<string, unknown>): Promise<unknown> =>
    Promise.resolve(undefined),
)
let mockAccount: {did: string} | undefined = {did}
let mockModeration: object | undefined = {}
const mockModerate = jest.fn((view: {uri: string}, _opts: unknown) => ({
  ui: () => ({
    filters:
      view.uri === muted.uri
        ? [{type: 'muted'}]
        : view.uri === blocked.uri
          ? [{type: 'blocked'}]
          : [],
  }),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  useAppviewClient: () => ({call: mockCall}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateUserList: (view: {uri: string}, opts: unknown) =>
    mockModerate(view, opts),
}))
function setup() {
  const client = new QueryClient({
    defaultOptions: {queries: {retry: false, gcTime: Infinity}},
  })
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  return {client, wrapper}
}
beforeEach(() => {
  jest.clearAllMocks()
  mockCall.mockReset()
  mockAccount = {did}
  mockModeration = {}
})

test.each(['all', 'curate', 'mod', 'all-including-subscribed'] as const)(
  'my lists retain original order, purpose/deduplication and paging: %s',
  async filter => {
    mockCall.mockImplementation((method, params) => {
      if (method === app.bsky.graph.getLists)
        return Promise.resolve(
          params.cursor
            ? {lists: [extra]}
            : {lists: [curate, mod], cursor: 'next'},
        )
      if (method === app.bsky.graph.getListMutes)
        return Promise.resolve({lists: [mod, muted]})
      if (method === app.bsky.graph.getListBlocks)
        return Promise.resolve({lists: [muted, blocked]})
      return Promise.reject(new Error('unexpected method'))
    })
    const {client, wrapper} = setup()
    const hook = renderHook(() => mine.useMyListsQuery(filter), {wrapper})
    await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
    const expected =
      filter === 'all'
        ? [curate, mod, extra]
        : filter === 'curate'
          ? [curate, extra]
          : filter === 'mod'
            ? [mod, muted, blocked]
            : [curate, mod, extra, muted, blocked]
    expect(hook.result.current.data).toEqual(expected)
    expected.forEach((value, i) =>
      expect(hook.result.current.data?.[i]).toBe(value),
    )
    const owned = mockCall.mock.calls.filter(
      ([method]) => method === app.bsky.graph.getLists,
    )
    expect(owned.map(([, params]) => params)).toEqual([
      {actor: did, cursor: undefined, limit: 50},
      {actor: did, cursor: 'next', limit: 50},
    ])
    expect(
      mockCall.mock.calls.filter(
        ([method]) =>
          method === app.bsky.graph.getListMutes ||
          method === app.bsky.graph.getListBlocks,
      ),
    ).toHaveLength(
      filter === 'mod' || filter === 'all-including-subscribed' ? 2 : 0,
    )
    expect(client.getQueryData(mine.RQKEY(filter))).toBe(
      hook.result.current.data,
    )
    const invalidate = jest.spyOn(client, 'invalidateQueries')
    mine.invalidate(client, filter)
    mine.invalidate(client)
    expect(invalidate.mock.calls).toEqual([
      [{queryKey: ['my-lists', filter]}],
      [{queryKey: ['my-lists']}],
    ])
    hook.unmount()
    client.clear()
  },
)

test('my lists query is disabled while logged out', () => {
  mockAccount = undefined
  const {client, wrapper} = setup()
  const hook = renderHook(() => mine.useMyListsQuery('all'), {wrapper})
  expect(mockCall).not.toHaveBeenCalled()
  expect(hook.result.current.fetchStatus).toBe('idle')
  hook.unmount()
  client.clear()
})

test('profile lists retain muted lists, filter other causes, and preserve raw page and list shape', async () => {
  const symbol = Symbol('open page field')
  mockCall.mockResolvedValue({
    lists: [curate, muted, blocked],
    cursor: 'next',
    [symbol]: 42,
  })
  const {client, wrapper} = setup()
  const hook = renderHook(
    ({enabled}: {enabled: boolean}) =>
      profile.useProfileListsQuery(did, {enabled}),
    {wrapper, initialProps: {enabled: false}},
  )
  expect(mockCall).not.toHaveBeenCalled()
  hook.rerender({enabled: true})
  await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
  const result = hook.result.current.data!
  expect(result.pages[0].lists).toEqual([curate, muted])
  expect(result.pages[0].lists[1]).toBe(muted)
  expect(Reflect.get(result.pages[0], symbol)).toBe(42)
  expect(result.pages[0].cursor).toBe('next')
  expect(mockCall.mock.lastCall).toEqual([
    app.bsky.graph.getLists,
    {actor: did, limit: 30, cursor: undefined},
  ])
  expect(profile.RQKEY(did)).toEqual(['profile-lists', did])
  expect(mockModerate).toHaveBeenCalledWith(blocked, mockModeration)
  expect(hook.result.current.hasNextPage).toBe(true)
  hook.unmount()
  client.clear()
})
