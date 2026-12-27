import {type PropsWithChildren} from 'react'
import {i18n} from '@lingui/core'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {messages} from '#/locale/locales/en/messages'
import {app} from '#/lexicons'
import * as feed from './feedQueries'

const mockCall = jest.fn(
  (_method: unknown, _params: Record<string, unknown>): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockPrecache = jest.fn((..._args: unknown[]) => {})
let mockHasSession = true
let mockPreferences: {savedFeeds: object[]} | undefined
let mockPrefsLoading = false
let mockModerationOpts: object | undefined
const mockFiltered = new Set<string>()
const mockBlurred = new Set<string>()
const mockModerate = jest.fn((view: {uri: string}, _opts: unknown) => ({
  ui: (context: string) => ({
    filter: context === 'contentList' && mockFiltered.has(view.uri),
    blur: context === 'contentMedia' && mockBlurred.has(view.uri),
  }),
}))
jest.mock('#/state/session', () => ({
  useAppviewClient: () => ({call: mockCall}),
  useSession: () => ({hasSession: mockHasSession}),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({
    data: mockPreferences,
    isLoading: mockPrefsLoading,
  }),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModerationOpts,
}))
jest.mock('#/state/queries/resolveUri', () => ({
  precacheResolvedUri: (...args: unknown[]) => mockPrecache(...args),
}))
jest.mock('#/state/queries/listQueries', () => ({
  RQKEY: (uri: string) => ['list', uri],
}))
jest.mock('#/state/queries/StructuredQueryKey', () => ({
  createQueryKey: (root: string, args: object, options: object) => [
    root,
    args,
    options,
  ],
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateFeedGenerator: (view: {uri: string}, opts: unknown) =>
    mockModerate(view, opts),
}))

const creator = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'creator.test',
}
const makeGenerator = (key: string) => ({
  uri: `at://${creator.did}/app.bsky.feed.generator/${key}`,
  cid: key,
  creator,
  displayName: key,
})
const makeList = (key: string) => ({
  uri: `at://${creator.did}/app.bsky.graph.list/${key}`,
  cid: key,
  creator,
  name: key,
})
const one = makeGenerator('one')
const two = makeGenerator('two')
const three = makeGenerator('three')
const saved = makeGenerator('saved')
const filtered = makeGenerator('filtered')
const privateFeed = {
  ...makeGenerator('private'),
  uri: feed.KNOWN_AUTHED_ONLY_FEEDS[0],
}
const list = makeList('list')
const badList = makeList('bad-list')
const config = (id: string, type: string, value: string, pinned = true) => ({
  id,
  type,
  value,
  pinned,
})
const listConfig = config('l', 'list', list.uri)
const feedConfig = config('f', 'feed', one.uri)
const timeline = config('t', 'timeline', 'following')
const badListConfig = config('bad', 'list', badList.uri)
const unknownConfig = config('unknown', 'other', one.uri)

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
  mockHasSession = true
  mockPreferences = {savedFeeds: []}
  mockPrefsLoading = false
  mockModerationOpts = {}
  mockFiltered.clear()
  mockBlurred.clear()
  i18n.loadAndActivate({locale: 'en', messages})
})

test('popular feeds preserve filters, cache raw source views and fetch additional pages exactly once', async () => {
  mockHasSession = false
  mockPreferences = {savedFeeds: [config('s', 'feed', saved.uri)]}
  mockFiltered.add(filtered.uri)
  const symbol = Symbol('open SDK output')
  mockCall
    .mockResolvedValueOnce({
      feeds: [privateFeed, saved, filtered, one],
      cursor: 'next',
      [symbol]: 42,
    })
    .mockResolvedValueOnce({feeds: [two, three], cursor: 'third'})
  const {client, wrapper} = setup()
  const hook = renderHook(() => feed.useGetPopularFeedsQuery({limit: 3}), {
    wrapper,
  })
  await waitFor(() => expect(hook.result.current.data?.pages.length).toBe(2))
  expect(
    hook.result.current.data?.pages.map(page =>
      page.feeds.map(view => view.uri),
    ),
  ).toEqual([[one.uri], [two.uri, three.uri]])
  expect(Reflect.get(hook.result.current.data!.pages[0], symbol)).toBe(42)
  expect(mockCall.mock.calls).toEqual([
    [
      app.bsky.unspecced.getPopularFeedGenerators,
      {limit: 3, cursor: undefined},
    ],
    [app.bsky.unspecced.getPopularFeedGenerators, {limit: 3, cursor: 'next'}],
  ])
  expect(mockModerate.mock.calls.some(([view]) => view === privateFeed)).toBe(
    false,
  )
  expect(mockModerate.mock.calls.some(([view]) => view === saved)).toBe(true)
  expect(
    client.getQueryData(feed.feedSourceInfoQueryKey({uri: filtered.uri})),
  ).toHaveProperty('view', filtered)
  expect(mockPrecache).toHaveBeenCalledTimes(6)
  expect(hook.result.current.hasNextPage).toBe(true)
  hook.unmount()
  client.clear()
})

test('popular search uses the requested query and content-media moderation, including explicit disabled', async () => {
  mockBlurred.add(filtered.uri)
  mockCall.mockResolvedValue({feeds: [filtered, one], cursor: 'next'})
  const {client, wrapper} = setup()
  const hook = renderHook(
    ({enabled}: {enabled: boolean}) =>
      feed.usePopularFeedsSearch({query: 'term', enabled}),
    {wrapper, initialProps: {enabled: false}},
  )
  expect(mockCall).not.toHaveBeenCalled()
  hook.rerender({enabled: true})
  await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
  expect(mockCall.mock.calls[0]).toEqual([
    app.bsky.unspecced.getPopularFeedGenerators,
    {limit: 15, query: 'term', cursor: undefined},
  ])
  expect(hook.result.current.data?.pages[0].feeds).toEqual([one])
  expect(
    client.getQueryData(feed.createPopularFeedsSearchQueryKey('term')),
  ).toBeDefined()
  hook.unmount()
  client.clear()
})

test.each([false, true])(
  'search mutation filters only when moderation options exist: %s',
  async moderate => {
    mockModerationOpts = moderate ? {} : undefined
    mockBlurred.add(filtered.uri)
    mockCall.mockResolvedValue({feeds: [filtered, one]})
    const {client, wrapper} = setup()
    const hook = renderHook(() => feed.useSearchPopularFeedsMutation(), {
      wrapper,
    })
    await act(async () => {
      const result = await hook.result.current.mutateAsync('term')
      expect(result).toEqual(moderate ? [one] : [filtered, one])
    })
    expect(mockCall.mock.calls[0]).toEqual([
      app.bsky.unspecced.getPopularFeedGenerators,
      {limit: 10, query: 'term'},
    ])
    hook.unmount()
    client.clear()
  },
)

test('pinned query preserves order, native parallel requests, raw view and config identities; ignores rejected list', async () => {
  mockPreferences = {
    savedFeeds: [listConfig, feedConfig, timeline, badListConfig],
  }
  let settleFeeds!: (value: unknown) => void
  let settleList!: (value: unknown) => void
  let rejectBad!: (reason: Error) => void
  mockCall.mockImplementation((_method, params) =>
    params.feeds
      ? new Promise(resolve => {
          settleFeeds = resolve
        })
      : params.list === list.uri
        ? new Promise(resolve => {
            settleList = resolve
          })
        : new Promise((_resolve, reject) => {
            rejectBad = reject
          }),
  )
  const {client, wrapper} = setup()
  const hook = renderHook(() => feed.usePinnedFeedsInfos(), {wrapper})
  expect(mockCall).toHaveBeenCalledTimes(3)
  await act(async () => {
    settleList({list})
    rejectBad(new Error('missing'))
    settleFeeds({feeds: [one]})
    await Promise.resolve()
  })
  await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
  const result = hook.result.current.data!
  expect(result.map(item => item.savedFeed)).toEqual([
    listConfig,
    feedConfig,
    timeline,
  ])
  expect(result[0].savedFeed).toBe(listConfig)
  expect(result[0].view).toBe(list)
  expect(result[1].view).toBe(one)
  expect(result[2]).toMatchObject({
    displayName: 'Following',
    feedDescriptor: 'following',
  })
  expect(Object.hasOwn(result[2], 'view')).toBe(false)
  expect(
    client.getQueryData([
      'feed-info',
      {kind: 'pinned', feedUris: [list.uri, one.uri, 'following', badList.uri]},
      {persistedVersion: 1},
    ]),
  ).toBe(result)
  hook.unmount()
  client.clear()
})

test('a rejected feed batch fails the pinned query with the original error', async () => {
  mockPreferences = {savedFeeds: [feedConfig]}
  const error = new Error('feed batch failed')
  mockCall.mockRejectedValueOnce(error)
  const {client, wrapper} = setup()
  const hook = renderHook(() => feed.usePinnedFeedsInfos(), {wrapper})
  await waitFor(() => expect(hook.result.current.isError).toBe(true))
  expect(hook.result.current.error).toBe(error)
  hook.unmount()
  client.clear()
})

test('logged out pinned query returns the stable Discover stub without requesting data', async () => {
  mockHasSession = false
  const {client, wrapper} = setup()
  const hook = renderHook(() => feed.usePinnedFeedsInfos(), {wrapper})
  await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
  expect(mockCall).not.toHaveBeenCalled()
  expect(hook.result.current.data?.[0]).toMatchObject({
    displayName: 'Discover',
    savedFeed: {id: 'pwi-discover'},
  })
  expect(Object.hasOwn(hook.result.current.data![0], 'view')).toBe(false)
  hook.unmount()
  client.clear()
})

test.each([false, true])(
  'saved feeds ignore failures, retain order/identities and omit unknown saved types: feed batch fails %s',
  async failFeeds => {
    mockPreferences = {
      savedFeeds: [
        listConfig,
        feedConfig,
        timeline,
        badListConfig,
        unknownConfig,
      ],
    }
    let settleFeeds!: (value: unknown) => void
    let rejectFeeds!: (reason: Error) => void
    mockCall.mockImplementation((_method, params) =>
      params.feeds
        ? new Promise((resolve, reject) => {
            settleFeeds = resolve
            rejectFeeds = reject
          })
        : params.list === list.uri
          ? Promise.resolve({list})
          : Promise.reject(new Error('missing list')),
    )
    const {client, wrapper} = setup()
    const hook = renderHook(() => feed.useSavedFeeds(), {wrapper})
    expect(hook.result.current.data).toEqual({count: 5, feeds: []})
    expect(hook.result.current.isPlaceholderData).toBe(true)
    await act(async () => {
      if (failFeeds) {
        rejectFeeds(new Error('missing feeds'))
      } else {
        settleFeeds({feeds: [one]})
      }
      await Promise.resolve()
    })
    await waitFor(() =>
      expect(hook.result.current.isPlaceholderData).toBe(false),
    )
    const data = hook.result.current.data!
    expect(data.feeds.map(item => item.config)).toEqual(
      failFeeds ? [listConfig, timeline] : [listConfig, feedConfig, timeline],
    )
    expect(data.feeds[0].view).toBe(list)
    expect(data.feeds[0].config).toBe(listConfig)
    expect(data.feeds.at(-1)).toEqual({
      type: 'timeline',
      config: timeline,
      view: undefined,
    })
    expect(data.count).toBe(failFeeds ? 2 : 3)
    expect(client.getQueryData(['list', list.uri])).toBe(list)
    expect(
      client.getQueryData(feed.feedSourceInfoQueryKey({uri: one.uri})),
    ).toEqual(failFeeds ? undefined : expect.objectContaining({view: one}))
    hook.unmount()
    client.clear()
  },
)

test.each([undefined, '', one.uri])(
  'feed detail keeps the null result and exact raw view for %s',
  async uri => {
    mockCall.mockResolvedValue({view: one})
    const {client, wrapper} = setup()
    const hook = renderHook(() => feed.useFeedInfo(uri), {wrapper})
    await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
    if (uri) {
      expect(hook.result.current.data?.view).toBe(one)
    } else {
      expect(hook.result.current.data).toBeNull()
      expect(mockCall).not.toHaveBeenCalled()
    }
    hook.unmount()
    client.clear()
  },
)

test('popular pagination is capped at six pages even if every page is filtered', async () => {
  mockFiltered.add(filtered.uri)
  for (let i = 0; i < 6; i++)
    mockCall.mockResolvedValueOnce({feeds: [filtered], cursor: `cursor-${i}`})
  const {client, wrapper} = setup()
  const hook = renderHook(() => feed.useGetPopularFeedsQuery({limit: 0}), {
    wrapper,
  })
  await waitFor(() => expect(hook.result.current.data?.pages.length).toBe(6))
  expect(mockCall).toHaveBeenCalledTimes(6)
  expect(mockCall.mock.calls.map(([, params]) => params.limit)).toEqual([
    10, 10, 10, 10, 10, 10,
  ])
  expect(
    hook.result.current.data?.pages.every(page => page.feeds.length === 0),
  ).toBe(true)
  expect(feed.createGetPopularFeedsQueryKey()).toEqual([
    'getPopularFeeds',
    undefined,
  ])
  expect(feed.createGetPopularFeedsQueryKey({limit: 0})).toEqual([
    'getPopularFeeds',
    0,
  ])
  hook.unmount()
  client.clear()
})

test('pinned query waits for preferences loading', () => {
  mockPrefsLoading = true
  mockPreferences = {savedFeeds: [feedConfig]}
  const {client, wrapper} = setup()
  const hook = renderHook(() => feed.usePinnedFeedsInfos(), {wrapper})
  expect(mockCall).not.toHaveBeenCalled()
  expect(hook.result.current.fetchStatus).toBe('idle')
  hook.unmount()
  client.clear()
})
