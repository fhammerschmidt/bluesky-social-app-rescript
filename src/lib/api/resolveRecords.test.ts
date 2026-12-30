import {beforeEach, expect, jest, test} from '@jest/globals'

import {
  EmbeddingDisabledError,
  imageToThumb,
  type LinkResolvers,
  resolveGif,
  resolveLink,
} from '#/lib/api/resolve'
import {type Gif} from '#/features/gifPicker/types'
import {app, chat, com} from '#/lexicons'

const mockCall =
  jest.fn<(method: unknown, params: unknown) => Promise<unknown>>()
const mockChat =
  jest.fn<(method: unknown, params: unknown) => Promise<unknown>>()
const mockShort = jest.fn<(uri: string) => Promise<string>>()
const mockDownload = jest.fn<(...args: unknown[]) => Promise<unknown>>()
const mockCreate = jest.fn<(...args: unknown[]) => Promise<unknown>>()
const mockMeta =
  jest.fn<
    (uri: string, signal: unknown, start: () => void) => Promise<unknown>
  >()
const mockEvents: unknown[] = []
jest.mock('#/lib/link-meta/linkMetaShortLink', () => ({
  resolveShortLink: (uri: string) => mockShort(uri),
}))
jest.mock('#/lib/media/manip', () => ({
  downloadAndResize: (...args: unknown[]) => mockDownload(...args),
}))
jest.mock('#/state/ComposerImageState', () => ({
  createComposerImage: (...args: unknown[]) => mockCreate(...args),
}))
jest.mock('#/lib/link-meta/linkMeta', () => ({
  getLinkMeta: (uri: string, signal: unknown, start: () => void) =>
    mockMeta(uri, signal, start),
}))
jest.mock('#/lib/link-meta/linkPreviewTelemetry', () => ({
  createLinkPreviewTelemetry: () => ({
    startMetadata: () => mockEvents.push('start'),
    finishMetadata: (image: boolean) => mockEvents.push(['metadata', image]),
    startThumbnail: () => mockEvents.push('thumb'),
    finish: (outcome: string) => mockEvents.push(outcome),
  }),
}))

const clients = {
  appviewClient: {call: mockCall},
  chatClient: {call: mockChat},
} as unknown as LinkResolvers
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const view = {
  uri: 'at://' + did + '/app.bsky.feed.post/3jzfcijpj2z2a',
  cid: 'cid',
  [Symbol('opaque')]: 'payload',
}
const token = {RE_EXN_ID: 'NotAReScriptException'}
const uri = 'https://docs.example/article'

beforeEach(() => {
  jest.resetAllMocks()
  mockEvents.length = 0
})

test.each([
  [
    'post',
    'post',
    app.bsky.feed.getPosts,
    {posts: [view]},
    'uris',
    'app.bsky.feed.post',
  ],
  [
    'feed',
    'feed',
    app.bsky.feed.getFeedGenerator,
    {view},
    'feed',
    'app.bsky.feed.generator',
  ],
  [
    'lists',
    'list',
    app.bsky.graph.getList,
    {list: view},
    'list',
    'app.bsky.graph.list',
  ],
] as const)(
  'record branch %s preserves SDK view and request',
  async (path, kind, schema, data, key, collection) => {
    mockCall.mockResolvedValueOnce({did}).mockResolvedValueOnce(data)
    const result = await resolveLink(
      clients,
      `https://bsky.app/profile/alice.example/${path}/rkey`,
    )
    const recordUri = `at://${did}/${collection}/rkey`
    expect(mockCall.mock.calls).toEqual([
      [com.atproto.identity.resolveHandle, {handle: 'alice.example'}],
      [schema, {[key]: key === 'uris' ? [recordUri] : recordUri}],
    ])
    expect(result).toStrictEqual({
      type: 'record',
      record: {cid: view.cid, uri: view.uri},
      kind,
      view,
    })
    if (result.type !== 'record') throw new Error('missing record')
    expect(result.view).toBe(view)
    expect(Object.keys(result.record)).toEqual(
      kind === 'post' ? ['cid', 'uri'] : ['uri', 'cid'],
    )
    expect(mockChat).not.toHaveBeenCalled()
  },
)

test.each(['start', 'starter-pack'])(
  'starter pack %s resolves direct did without fetch',
  async path => {
    mockCall.mockResolvedValueOnce({starterPack: view})
    const result = await resolveLink(
      clients,
      `https://bsky.app/${path}/${did}/rkey`,
    )
    expect(mockCall.mock.calls).toEqual([
      [
        app.bsky.graph.getStarterPack,
        {starterPack: `at://${did}/app.bsky.graph.starterpack/rkey`},
      ],
    ])
    expect(result).toStrictEqual({
      type: 'record',
      record: {cid: view.cid, uri: view.uri},
      kind: 'starter-pack',
      view,
    })
    if (result.type !== 'record') throw new Error('missing record')
    expect(result.view).toBe(view)
  },
)

test.each([view, undefined])(
  'invite preserves raw preview including absent slot',
  async preview => {
    mockChat.mockResolvedValueOnce({joinLinkPreviews: preview ? [preview] : []})
    const url = 'https://bsky.app/chat/AbCd123'
    const result = await resolveLink(clients, url)
    expect(mockChat.mock.calls).toEqual([
      [chat.bsky.group.getJoinLinkPreviews, {codes: ['AbCd123']}],
    ])
    expect(result).toStrictEqual({
      type: 'chat-invite',
      uri: url,
      code: 'AbCd123',
      view: preview,
    })
    if (result.type !== 'chat-invite') throw new Error('missing preview')
    expect(result.view).toBe(preview)
    expect(Object.hasOwn(result, 'view')).toBe(true)
    expect(mockCall).not.toHaveBeenCalled()
  },
)

test('short link resolves once and follows normal record branch', async () => {
  const url = 'https://go.bsky.app/xyz'
  mockShort.mockResolvedValueOnce(`https://bsky.app/profile/${did}/post/rkey`)
  mockCall.mockResolvedValueOnce({posts: [view]})
  expect(await resolveLink(clients, url)).toMatchObject({kind: 'post', view})
  expect(mockShort.mock.calls).toEqual([[url]])
  expect(mockCall.mock.calls).toEqual([
    [app.bsky.feed.getPosts, {uris: [`at://${did}/app.bsky.feed.post/rkey`]}],
  ])
})

test('disabled embed retains public class and missing post error', async () => {
  const url = `https://bsky.app/profile/${did}/post/rkey`
  mockCall
    .mockResolvedValueOnce({
      posts: [{...view, viewer: {embeddingDisabled: true}}],
    })
    .mockResolvedValueOnce({posts: []})
  await expect(resolveLink(clients, url)).rejects.toBeInstanceOf(
    EmbeddingDisabledError,
  )
  await expect(resolveLink(clients, url)).rejects.toThrow(
    'getPost: post not found',
  )
})

test('raw SDK rejection is not wrapped', async () => {
  mockCall.mockRejectedValueOnce(token)
  await expect(
    resolveLink(clients, `https://bsky.app/profile/${did}/post/rkey`),
  ).rejects.toBe(token)
})

test('external absent image preserves own keys, raw fields, and cleanup timing', async () => {
  const observed: string[] = []
  const source = {
    url: uri,
    title: null,
    description: undefined,
    author: `at://${did}`,
    associatedRefs: view,
    view,
    data: token,
    get image() {
      observed.push('image')
      return ''
    },
  }
  mockMeta.mockImplementationOnce((_url, _signal, start) => {
    start()
    return Promise.resolve(source)
  })
  const promise = resolveLink(clients, uri)
  expect(mockEvents).toEqual(['start'])
  await Promise.resolve()
  expect(mockEvents).toEqual([
    'start',
    ['metadata', false],
    'no_image',
    'error',
  ])
  expect(observed).toEqual(['image', 'image', 'image', 'image'])
  const result = await promise
  expect(result).toStrictEqual({
    type: 'external',
    uri,
    title: '',
    description: '',
    thumb: undefined,
    authorDid: did,
    associatedRefs: view,
    view,
    data: token,
  })
  expect(mockDownload).not.toHaveBeenCalled()
})

test('raw metadata rejection still finishes telemetry in the original continuation', async () => {
  mockMeta.mockImplementationOnce((_url, _signal, start) => {
    start()
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- arbitrary native SDK rejection identity
    return Promise.reject(token)
  })
  const promise = resolveLink(clients, uri)
  const handled = expect(promise).rejects.toBe(token)
  await Promise.resolve()
  expect(mockEvents).toEqual(['start', 'error'])
  await handled
})

test('GIF slugs and thumb preserve URL and raw thumbnail; native catch swallows raw errors', async () => {
  const media = {url: 'https://static.klipy.com/path/gif.foo', dims: [64, 32]}
  const gif = {
    media_formats: {
      gif: media,
      preview: {url: 'https://images.example/preview'},
      mp4: {url: 'https://static.klipy.com/a/mp4.slug.mp4'},
      webm: {url: 'https://static.klipy.com/a/webm.slug.webm'},
    },
    content_description: '',
    title: 'Caption',
  } as unknown as Gif
  mockDownload.mockResolvedValueOnce(view).mockRejectedValueOnce(token)
  mockCreate.mockResolvedValueOnce(token)
  const result = await resolveGif(gif)
  expect(result).toMatchObject({
    type: 'external',
    title: 'Caption',
    uri: 'https://static.klipy.com/path/gif.foo?hh=32&ww=64&mp4=mp4.slug&webm=webm.slug',
  })
  expect(result.thumb).toBe(token)
  expect(mockCreate.mock.calls).toEqual([[view]])
  expect(await imageToThumb('https://images.example/fail')).toBeUndefined()
  expect(mockDownload.mock.calls.map(([args]) => args)).toEqual([
    expect.objectContaining({
      uri: 'https://images.example/preview',
      timeout: 15000,
    }),
    expect.objectContaining({
      uri: 'https://images.example/fail',
      timeout: 15000,
    }),
  ])
})
