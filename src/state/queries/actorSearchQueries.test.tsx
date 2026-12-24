import {type PropsWithChildren} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {app} from '#/lexicons'
import * as queries from './actorSearchQueries'
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const other = 'did:plc:zzzzzzzzzzzzzzzzzzzzzzzz'
const mockCall = jest.fn(
  (_method: unknown, _params: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
jest.mock('#/state/session', () => ({
  useAppviewClient: () => ({call: mockCall}),
}))
function setup() {
  const client = new QueryClient({
    defaultOptions: {
      queries: {retry: false, gcTime: Infinity, structuralSharing: false},
    },
  })
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  return {client, wrapper}
}
beforeEach(() => mockCall.mockReset())

test('default enabled semantics, exact query key/cursor, selected page deduplication and untouched raw cache objects', async () => {
  const {client, wrapper} = setup()
  const first = {did, handle: 'first.test'},
    duplicate = {did, handle: 'duplicate.test'},
    next = {did: other, handle: 'other.test'}
  const rawFirst = {actors: [first, duplicate], cursor: 'next'},
    rawSecond = {actors: [duplicate, next]}
  mockCall.mockResolvedValueOnce(rawFirst).mockResolvedValueOnce(rawSecond)
  expect(queries.RQKEY('search')).toEqual(['actor-search', 'search', undefined])
  const hook = renderHook(
    (props: {query: string; enabled?: boolean; limit?: number}) =>
      queries.useActorSearch(props),
    {wrapper, initialProps: {query: 'search', enabled: false, limit: 10}},
  )
  expect(mockCall).not.toHaveBeenCalled()
  hook.rerender({query: 'search', limit: 10})
  await waitFor(() => expect(hook.result.current.data?.pages.length).toBe(1))
  expect(hook.result.current.data?.pages[0]).toEqual({actors: [first]})
  expect(Object.hasOwn(hook.result.current.data!.pages[0], 'cursor')).toBe(
    false,
  )
  expect(hook.result.current.data?.pages[0].actors[0]).toBe(first)
  expect(hook.result.current.hasNextPage).toBe(true)
  await act(async () => {
    await hook.result.current.fetchNextPage()
  })
  await waitFor(() => expect(hook.result.current.data?.pages.length).toBe(2))
  expect(hook.result.current.data?.pages).toEqual([
    {actors: [first]},
    {actors: [next]},
  ])
  expect(hook.result.current.data?.pages[1].actors[0]).toBe(next)
  expect(hook.result.current.hasNextPage).toBe(false)
  expect(mockCall.mock.calls).toEqual([
    [app.bsky.actor.searchActors, {q: 'search', limit: 10, cursor: undefined}],
    [app.bsky.actor.searchActors, {q: 'search', limit: 10, cursor: 'next'}],
  ])
  const data = client.getQueryData<{pages: unknown[]; pageParams: unknown[]}>(
    queries.RQKEY('search', 10),
  )!
  expect(data.pages[0]).toBe(rawFirst)
  expect(data.pages[1]).toBe(rawSecond)
  expect(data.pageParams).toEqual([undefined, 'next'])
  expect([...queries.findAllProfilesInQueryData(client, did)]).toEqual([
    first,
    duplicate,
    duplicate,
  ])
  hook.unmount()
  client.clear()
})

test('enabled false blocks empty query, omitted enabled preserves the original automatic fetch and default limit', async () => {
  const {client, wrapper} = setup()
  mockCall.mockResolvedValueOnce({actors: []})
  const hook = renderHook(
    (props: {query: string; enabled?: boolean}) =>
      queries.useActorSearch(props),
    {wrapper, initialProps: {query: '', enabled: true}},
  )
  expect(mockCall).not.toHaveBeenCalled()
  hook.rerender({query: ''})
  await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
  expect(mockCall).toHaveBeenLastCalledWith(app.bsky.actor.searchActors, {
    q: '',
    limit: 25,
    cursor: undefined,
  })
  hook.unmount()
  client.clear()
})

test('cache iterator starts lazily and eagerly flattens each selected cache entry before yielding', () => {
  const {client} = setup()
  const first = {did, handle: 'first.test'},
    second = {did, handle: 'second.test'},
    replacement = {did, handle: 'replaced.test'},
    late = {did, handle: 'late.test'}
  const key = queries.RQKEY('initial', 25)
  client.setQueryData(key, {pages: [{actors: [first]}, {actors: [second]}]})
  const spy = jest.spyOn(client, 'getQueriesData')
  const iterator = queries.findAllProfilesInQueryData(client, did)
  const cached = client.getQueryData<{pages: Array<{actors: object[]}>}>(key)!
  cached.pages[0].actors[0] = replacement
  expect(spy).not.toHaveBeenCalled()
  expect(iterator.next().value).toBe(replacement)
  cached.pages[1].actors[0] = late
  client.setQueryData(queries.RQKEY('later', 25), {pages: [{actors: [late]}]})
  expect(iterator.next().value).toBe(second)
  expect(iterator.next().done).toBe(true)
  expect(spy).toHaveBeenCalledTimes(1)
  client.clear()
})
