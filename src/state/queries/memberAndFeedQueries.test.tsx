import {type PropsWithChildren} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {renderHook, waitFor} from '@testing-library/react-native'

import {app} from '#/lexicons'
import * as members from './listMembersQueries'
import * as membership from './listsWithMembershipQueries'
import * as feedgens from './profileFeedgensQueries'

const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const other = 'did:plc:other'
const uri = `at://${did}/app.bsky.graph.list/list`
const profile = (name: string, identity = did) => ({
  did: identity,
  handle: `${name}.test`,
  displayName: name,
})
const creator = profile('creator'),
  first = profile('first'),
  second = profile('second'),
  third = profile('third'),
  notMatching = profile('other', other)
const item = (subject: object, ordinal: number) => ({
  uri: `at://${did}/app.bsky.graph.listitem/i${ordinal}`,
  subject,
})
const list = {uri, name: 'list', creator}
const otherList = {uri: `${uri}-other`, name: 'other', creator: notMatching}
const mockCall = jest.fn(
  (_method: unknown, _params: Record<string, unknown>): Promise<unknown> =>
    Promise.resolve(undefined),
)
let mockModeration: object | undefined = {}
const mockModerate = jest.fn((view: {uri: string}, _opts: unknown) => ({
  ui: () => ({
    filters: view.uri.endsWith('/blocked')
      ? [{type: 'blocked'}]
      : view.uri.endsWith('/muted')
        ? [{type: 'muted'}]
        : [],
  }),
}))
jest.mock('#/state/session', () => ({
  useAppviewClient: () => ({call: mockCall}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/queries/StructuredQueryKey', () => ({
  createQueryKey: (root: string, args: object, options: object = {}) => [
    root,
    args,
    options,
  ],
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateFeedGenerator: (view: {uri: string}, opts: unknown) =>
    mockModerate(view, opts),
}))
function setup(structuralSharing = true) {
  const client = new QueryClient({
    defaultOptions: {
      queries: {retry: false, gcTime: Infinity, structuralSharing},
    },
  })
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  return {client, wrapper}
}
beforeEach(() => {
  jest.clearAllMocks()
  mockCall.mockReset()
  mockModeration = {}
})

test('list member cache iterator preserves lazy family reads, identity, order and yield* consumption', () => {
  const {client} = setup()
  const spy = jest.spyOn(client, 'getQueriesData')
  client.setQueryData(members.RQKEY(uri), {
    pages: [
      {list, items: [item(first, 1), item(notMatching, 2)]},
      {list: otherList, items: [item(second, 3)]},
    ],
  })
  client.setQueryData(members.RQKEY_ALL(uri), [
    item(first, 4),
    item(notMatching, 5),
  ])
  const iter = members.findAllProfilesInQueryData(client, did)
  expect(spy).not.toHaveBeenCalled()
  expect(iter.next().value).toBe(creator)
  expect(spy.mock.calls).toEqual([[{queryKey: ['list-members']}]])
  // The second family is looked up only after all pages in the first have yielded.
  client.setQueryData(members.RQKEY_ALL(uri), [item(third, 6)])
  const cachedThird = client.getQueryData<Array<{subject: object}>>(
    members.RQKEY_ALL(uri),
  )![0].subject
  expect(iter.next().value).toBe(first)
  expect(iter.next().value).toBe(second)
  expect(spy).toHaveBeenCalledTimes(1)
  expect(cachedThird).toEqual(third)
  expect(iter.next().value).toBe(cachedThird)
  expect(spy.mock.calls).toEqual([
    [{queryKey: ['list-members']}],
    [{queryKey: ['list-members-all']}],
  ])
  expect(iter.next()).toEqual({done: true, value: undefined})
  function* delegate() {
    yield* members.findAllProfilesInQueryData(client, did)
  }
  expect(Array.from(delegate())).toEqual([creator, first, second, third])
  spy.mockClear()
  const early = delegate()
  expect(early.next().value).toBe(creator)
  expect(early.return(undefined).done).toBe(true)
  expect(spy.mock.calls).toEqual([[{queryKey: ['list-members']}]])
  client.clear()
})

test('member query is disabled for missing URI; exact page limit and cache key are retained', async () => {
  const {client, wrapper} = setup()
  mockCall.mockResolvedValue({list, items: [item(first, 1)], cursor: 'next'})
  const hook = renderHook(
    (props: {uri?: string; limit?: number}) =>
      members.useListMembersQuery(props.uri, props.limit),
    {wrapper, initialProps: {}},
  )
  expect(mockCall).not.toHaveBeenCalled()
  hook.rerender({uri, limit: 17})
  await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
  expect(mockCall.mock.lastCall).toEqual([
    app.bsky.graph.getList,
    {list: uri, limit: 17, cursor: undefined},
  ])
  expect(hook.result.current.data?.pages[0].list).toBe(list)
  const spy = jest.spyOn(client, 'invalidateQueries')
  hook.unmount()
  await members.invalidateListMembersQuery({queryClient: client, uri})
  expect(spy.mock.calls).toEqual([
    [{queryKey: members.RQKEY(uri)}],
    [{queryKey: members.RQKEY_ALL(uri)}],
  ])
  client.clear()
})

test('profile feeds mutate the SDK array in place, sort numeric fallback stably and filter only non-muted causes', async () => {
  const makeFeed = (key: string, likeCount?: number | null) => ({
    uri: `at://${did}/app.bsky.feed.generator/${key}`,
    likeCount,
  })
  const a = makeFeed('a', NaN),
    b = makeFeed('b', null),
    large = makeFeed('large', 10),
    blocked = makeFeed('blocked', 20),
    muted = makeFeed('muted', 2),
    negative = makeFeed('negative', -1),
    missing = makeFeed('missing')
  const feeds = [a, b, large, blocked, muted, negative, missing]
  const symbol = Symbol('open page')
  mockCall.mockResolvedValue({feeds, cursor: 'next', [symbol]: 42})
  const {client, wrapper} = setup()
  const hook = renderHook(
    ({enabled}: {enabled: boolean}) =>
      feedgens.useProfileFeedgensQuery(did, {enabled}),
    {wrapper, initialProps: {enabled: false}},
  )
  expect(mockCall).not.toHaveBeenCalled()
  hook.rerender({enabled: true})
  await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
  expect(feeds).toEqual([blocked, large, muted, a, b, missing, negative])
  expect(hook.result.current.data?.pages[0].feeds).toEqual([
    large,
    muted,
    a,
    b,
    missing,
    negative,
  ])
  expect(hook.result.current.data?.pages[0].feeds[0]).toBe(large)
  expect(Reflect.get(hook.result.current.data!.pages[0], symbol)).toBe(42)
  expect(mockCall.mock.lastCall).toEqual([
    app.bsky.feed.getActorFeeds,
    {actor: did, limit: 50, cursor: undefined},
  ])
  expect(client.getQueryData(feedgens.RQKEY(did))).toBeDefined()
  hook.unmount()
  client.clear()
})

test('membership query preserves structured key and raw page, and optimistic updates only matching list', async () => {
  const {client, wrapper} = setup(false)
  const symbol = Symbol('member')
  const existing = {list, listItem: undefined, [symbol]: 1},
    unrelated = {list: otherList, listItem: item(notMatching, 8)}
  const page = {
    listsWithMembership: [existing, unrelated],
    cursor: 'next',
    [symbol]: 2,
  }
  mockCall.mockResolvedValue(page)
  const hook = renderHook(
    (props: {actor: string | undefined; enabled?: boolean}) =>
      membership.useListsWithMembershipQuery(props),
    {wrapper, initialProps: {actor: undefined}},
  )
  expect(mockCall).not.toHaveBeenCalled()
  hook.rerender({actor: did, enabled: false})
  expect(mockCall).not.toHaveBeenCalled()
  hook.rerender({actor: did})
  await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
  expect(mockCall.mock.lastCall).toEqual([
    app.bsky.graph.getListsWithMembership,
    {actor: did, limit: 50, cursor: undefined},
  ])
  const key = membership.createListsWithMembershipQueryKey({actor: did})
  expect(key).toEqual(['lists-with-membership', {actor: did}, {}])
  hook.unmount()
  const membershipUri = `at://${did}/app.bsky.graph.listitem/added`
  membership.updateListMembershipOptimistically({
    queryClient: client,
    actor: did,
    listUri: uri,
    membershipUri,
    subject: first as app.bsky.actor.defs.ProfileView,
  })
  type Cache = {
    pages: Array<{
      listsWithMembership: Array<{
        list: object
        listItem?: {uri: string; subject: object}
      }>
    }>
  }
  let cached = client.getQueryData<Cache>(key)!
  expect(cached.pages[0].listsWithMembership[0].list).toBe(list)
  expect(cached.pages[0].listsWithMembership[0].listItem?.subject).toBe(first)
  expect(cached.pages[0].listsWithMembership[0].listItem?.uri).toBe(
    membershipUri,
  )
  expect(cached.pages[0].listsWithMembership[1]).toBe(unrelated)
  expect(Reflect.get(cached.pages[0].listsWithMembership[0], symbol)).toBe(1)
  expect(Reflect.get(cached.pages[0], symbol)).toBe(2)
  membership.removeListMembershipOptimistically({
    queryClient: client,
    actor: did,
    listUri: uri,
  })
  cached = client.getQueryData<Cache>(key)!
  expect(cached.pages[0].listsWithMembership[0]).toHaveProperty(
    'listItem',
    undefined,
  )
  expect(cached.pages[0].listsWithMembership[1]).toBe(unrelated)
  client.clear()
})

test('all-members query keeps the original paginated result and cache identity', async () => {
  const {client, wrapper} = setup()
  const firstItem = item(first, 1)
  const secondItem = item(second, 2)
  mockCall
    .mockResolvedValueOnce({items: [firstItem], cursor: 'next'})
    .mockResolvedValueOnce({items: [secondItem]})
  const hook = renderHook(() => members.useAllListMembersQuery(uri), {wrapper})
  await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
  expect(hook.result.current.data?.[0]).toBe(firstItem)
  expect(hook.result.current.data?.[1]).toBe(secondItem)
  expect(client.getQueryData(members.RQKEY_ALL(uri))).toBe(
    hook.result.current.data,
  )
  hook.unmount()
  client.clear()
})
