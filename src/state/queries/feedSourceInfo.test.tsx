import {type PropsWithChildren} from 'react'
import {i18n} from '@lingui/core'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {renderHook, waitFor} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import * as info from './feedSourceInfo'

const mockCall = jest.fn(
  (_method: unknown, _params: unknown): Promise<unknown> =>
    Promise.resolve(undefined),
)
const mockPrecache = jest.fn((..._args: unknown[]) => {})
jest.mock('#/state/session', () => ({
  useAppviewClient: () => ({call: mockCall}),
  useSession: jest.fn(),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: jest.fn(),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: jest.fn(),
}))
jest.mock('#/state/queries/resolveUri', () => ({
  precacheResolvedUri: (...args: unknown[]) => mockPrecache(...args),
}))
jest.mock('#/state/queries/listQueries', () => ({
  RQKEY: (uri: string) => ['list', uri],
}))
jest.mock('#/state/queries/StructuredQueryKey', () => ({
  createQueryKey: jest.fn(),
}))

const creator = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'creator.test',
}
const generatorUri = `at://${creator.did}/app.bsky.feed.generator/example`
const listUri = `at://${creator.did}/app.bsky.graph.list/list-example`
const common = {
  cid: 'fixture-cid',
  creator,
  description: 'Hello https://example.test/中文',
  avatar: undefined,
}
const generator = {
  ...common,
  uri: generatorUri,
  displayName: '',
  likeCount: 0,
  acceptsInteractions: false,
  viewer: {like: 'like-uri'},
  contentMode: undefined,
} as unknown as app.bsky.feed.defs.GeneratorView
const list = {
  ...common,
  uri: listUri,
  name: '',
} as unknown as app.bsky.graph.defs.ListView

beforeEach(() => {
  jest.clearAllMocks()
  i18n.loadAndActivate({locale: 'en', messages: en})
})

test.each(['en', 'de'])(
  'hydration retains original objects, property order, rich text and locale %s',
  locale => {
    i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
    const hydrated = info.hydrateFeedGenerator(generator)
    const hydratedList = info.hydrateList(list)
    expect(hydrated.view).toBe(generator)
    expect(hydratedList.view).toBe(list)
    expect(hydrated.description.text).toBe(generator.description)
    expect(hydrated.description.facets?.length).toBeGreaterThan(0)
    expect(hydratedList.description.text).toBe(list.description)
    expect(hydrated.displayName).not.toBe('')
    expect(hydratedList.displayName).not.toBe('')
    expect(Object.keys(hydrated)).toEqual([
      'type',
      'view',
      'uri',
      'feedDescriptor',
      'cid',
      'route',
      'avatar',
      'displayName',
      'description',
      'creatorDid',
      'creatorHandle',
      'likeCount',
      'acceptsInteractions',
      'likeUri',
      'contentMode',
    ])
    expect(Object.keys(hydratedList)).toEqual([
      'type',
      'view',
      'uri',
      'feedDescriptor',
      'route',
      'cid',
      'avatar',
      'description',
      'creatorDid',
      'creatorHandle',
      'displayName',
      'contentMode',
    ])
    expect(hydrated.route).toMatchObject({
      href: `/profile/${creator.did}/feed/example`,
      name: 'CustomFeed',
    })
    expect(hydratedList.route).toMatchObject({
      href: `/profile/${creator.did}/lists/list-example`,
      name: 'ProfileList',
    })
    expect(info.isFeedSourceFeedInfo(hydrated)).toBe(true)
    expect(info.isFeedSourceFeedInfo(hydratedList)).toBe(false)
  },
)

test('honors explicit empty facets and original undefined viewer and nullable properties', () => {
  const view = {
    ...generator,
    descriptionFacets: [],
    viewer: undefined,
    avatar: null,
  } as unknown as typeof generator
  const hydrated = info.hydrateFeedGenerator(view)
  expect(hydrated.description.facets).toEqual([])
  expect(hydrated.description.facets).not.toBe(view.descriptionFacets)
  expect(hydrated.avatar).toBeNull()
  expect(hydrated).toHaveProperty('likeUri', undefined)
  expect(info.getAvatarTypeFromUri(generatorUri)).toBe('algo')
  expect(info.getAvatarTypeFromUri(listUri)).toBe('list')
})

test.each([generatorUri, listUri])(
  'the actual query calls the correct lexicon method and caches indefinitely: %s',
  async uri => {
    const isFeed = uri === generatorUri
    mockCall.mockResolvedValueOnce(isFeed ? {view: generator} : {list})
    const client = new QueryClient({
      defaultOptions: {queries: {gcTime: Infinity, retry: false}},
    })
    const wrapper = ({children}: PropsWithChildren) => (
      <QueryClientProvider client={client}>{children}</QueryClientProvider>
    )
    const hook = renderHook(() => info.useFeedSourceInfoQuery({uri}), {wrapper})
    await waitFor(() => expect(hook.result.current.isSuccess).toBe(true))
    expect(mockCall).toHaveBeenCalledTimes(1)
    expect(mockCall.mock.calls[0][1]).toEqual(
      isFeed ? {feed: uri} : {list: uri, limit: 1},
    )
    expect(hook.result.current.data?.view).toBe(isFeed ? generator : list)
    expect(client.getQueryData(info.feedSourceInfoQueryKey({uri}))).toBe(
      hook.result.current.data,
    )
    expect(hook.result.current.isStale).toBe(false)
    hook.unmount()
    client.clear()
  },
)

test('precache uses creator mapping and retains raw list view, hydrated generator view', () => {
  const client = new QueryClient()
  info.precacheFeedFromGeneratorView(client, generator)
  info.precacheList(client, list)
  expect(mockPrecache.mock.calls).toEqual([
    [client, creator.handle, creator.did],
    [client, creator.handle, creator.did],
  ])
  expect(
    client.getQueryData(info.feedSourceInfoQueryKey({uri: generatorUri})),
  ).toHaveProperty('view', generator)
  expect(client.getQueryData(['list', listUri])).toBe(list)
  client.clear()
})
