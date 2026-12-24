import {type PropsWithChildren} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {app} from '#/lexicons'
import * as queries from './actorStarterPacksQueries'

const mockCall = jest.fn(
  (_method: unknown, _params: object): Promise<unknown> =>
    Promise.resolve(undefined),
)
jest.mock('#/state/session', () => ({
  useAppviewClient: () => ({call: mockCall}),
}))
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const setup = () => {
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

test.each([
  [
    queries.useActorStarterPacksQuery,
    queries.RQKEY,
    queries.invalidateActorStarterPacksQuery,
    app.bsky.graph.getActorStarterPacks,
    'actor-starter-packs',
    'starterPacks',
  ],
  [
    queries.useActorStarterPacksWithMembershipsQuery,
    queries.RQKEY_WITH_MEMBERSHIP,
    queries.invalidateActorStarterPacksWithMembershipQuery,
    app.bsky.graph.getStarterPacksWithMembership,
    'actor-starter-packs-with-membership',
    'starterPacksWithMembership',
  ],
] as const)(
  'retains disabled and cursor behavior, native pages, keys and invalidation for %s',
  async (useQuery, key, invalidate, method, root, entries) => {
    const {client, wrapper} = setup()
    expect(key()).toEqual([root, undefined])
    expect(key('')).toEqual([root, ''])
    const symbol = Symbol('open page')
    const first = {[entries]: [{uri: 'first'}], cursor: 'next', [symbol]: 1}
    const second = {[entries]: [{uri: 'second'}], [symbol]: 2}
    mockCall.mockResolvedValueOnce(first).mockResolvedValueOnce(second)
    const hook = renderHook(
      (props: {did?: string; enabled?: boolean}) => useQuery(props),
      {wrapper, initialProps: {}},
    )
    expect(mockCall).not.toHaveBeenCalled()
    hook.rerender({did, enabled: false})
    expect(mockCall).not.toHaveBeenCalled()
    hook.rerender({did})
    await waitFor(() => expect(hook.result.current.data?.pages.length).toBe(1))
    expect(hook.result.current.data?.pages[0]).toBe(first)
    expect(hook.result.current.hasNextPage).toBe(true)
    await act(async () => {
      await hook.result.current.fetchNextPage()
    })
    await waitFor(() => expect(hook.result.current.data?.pages.length).toBe(2))
    expect(hook.result.current.data?.pages[1]).toBe(second)
    expect(hook.result.current.hasNextPage).toBe(false)
    expect(mockCall.mock.calls).toEqual([
      [method, {actor: did, limit: 10, cursor: undefined}],
      [method, {actor: did, limit: 10, cursor: 'next'}],
    ])
    hook.unmount()
    const spy = jest.spyOn(client, 'invalidateQueries')
    await invalidate({queryClient: client, did})
    expect(spy).toHaveBeenCalledWith({queryKey: [root, did]})
    expect(client.getQueryState(key(did))?.isInvalidated).toBe(true)
    client.clear()
  },
)
