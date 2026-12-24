import {afterEach, beforeEach, expect, jest, test} from '@jest/globals'

import {LINK_META_PROXY} from '#/lib/constants'
import {getLikelyType, getLinkMeta, LikelyType} from '#/lib/link-meta/linkMeta'
import {resolveShortLink} from '#/lib/link-meta/linkMetaShortLink'
import {logger} from '#/logger'

const mockLog = jest.fn()
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
const uri = 'https://docs.example/article?q=hi'
const token = {RE_EXN_ID: 'NativeFailure'}
const body = {
  error: '',
  url: 'https://docs.example/redirected',
  description: null,
  title: undefined,
  image: 'https://images.example/example.png',
  author: undefined,
  associated_refs: {uri: 'at://did:plc:a'},
  view: null,
  external_view: {[Symbol('opaque')]: true},
  data: token,
}

beforeEach(() => {
  jest.useFakeTimers()
  jest.clearAllMocks()
  jest.spyOn(console, 'error').mockImplementation(() => {})
  jest
    .spyOn(globalThis, 'fetch')
    .mockRejectedValue(new Error('unexpected network request'))
})
afterEach(() => {
  jest.useRealTimers()
  jest.restoreAllMocks()
})

const response = (value: unknown, status = 200) =>
  ({
    status,
    json: jest.fn<() => Promise<unknown>>().mockResolvedValue(value),
  }) as unknown as Response

test('numeric enum and likely-type checks match the original public API', () => {
  expect(LikelyType).toStrictEqual({
    0: 'HTML',
    1: 'Text',
    2: 'Image',
    3: 'Video',
    4: 'Audio',
    5: 'AtpData',
    6: 'Other',
    HTML: 0,
    Text: 1,
    Image: 2,
    Video: 3,
    Audio: 4,
    AtpData: 5,
    Other: 6,
  })
  expect(Object.keys(LikelyType)).toEqual([
    '0',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    'HTML',
    'Text',
    'Image',
    'Video',
    'Audio',
    'AtpData',
    'Other',
  ])
  expect(getLikelyType('bad url')).toBe(LikelyType.Other)
  expect(getLikelyType('https://images.example/abc.GIF?q=1')).toBe(
    LikelyType.Image,
  )
  expect(getLikelyType(new URL('https://images.example/abc.svgz'))).toBe(
    LikelyType.Image,
  )
  expect(getLikelyType('https://images.example/abc.gif/path')).toBe(
    LikelyType.HTML,
  )
})

test.each([
  ['https://bsky.app/profile/a.example/post/foo', LikelyType.AtpData],
  ['https://images.example/abc.PNG', LikelyType.Image],
  ['bad url', LikelyType.Other],
] as const)(
  'immediate path %s does not start fetch or timer',
  async (url, likelyType) => {
    const start = jest.fn()
    const result = await getLinkMeta(url, undefined, start)
    expect(result).toStrictEqual(
      likelyType === LikelyType.Other
        ? {error: 'Invalid URL', likelyType, url}
        : {likelyType, url},
    )
    expect(Object.keys(result)).toEqual(
      likelyType === LikelyType.Other
        ? ['error', 'likelyType', 'url']
        : ['likelyType', 'url'],
    )
    expect(start).not.toHaveBeenCalled()
    expect(fetch).not.toHaveBeenCalled()
    expect(jest.getTimerCount()).toBe(0)
  },
)

test.each([
  [uri, uri, true],
  ['https://on.soundcloud.com/abc', 'https://on.soundcloud.com/abc', true],
  [
    'https://i.giphy.com/media/abc/200.webp',
    'https://giphy.com/gifs/abc',
    true,
  ],
  [
    'https://bsky.app/start/a.example/key',
    'https://bsky.app/start/a.example/key',
    false,
  ],
  ['https://sub.bsky.app/example', 'https://sub.bsky.app/example', false],
] as const)(
  'metadata proxy request and raw fields %s',
  async (input, requestUrl, external) => {
    const start = jest.fn()
    jest.mocked(fetch).mockResolvedValueOnce(response(body))
    const pending = getLinkMeta(input, undefined, start)
    expect(start.mock.calls).toEqual(external ? [[]] : [])
    expect(fetch).toHaveBeenCalledWith(
      LINK_META_PROXY('') + encodeURIComponent(requestUrl),
      {signal: expect.any(AbortSignal)},
    )
    expect(jest.getTimerCount()).toBe(1)
    const result = await pending
    expect(result).toStrictEqual({
      likelyType: LikelyType.HTML,
      url: input.startsWith('https://on.soundcloud.com/')
        ? body.url
        : requestUrl,
      description: null,
      image: body.image,
      author: undefined,
      title: undefined,
      associatedRefs: body.associated_refs,
      view: body.external_view,
      data: token,
    })
    expect(Object.keys(result)).toEqual([
      'likelyType',
      'url',
      'description',
      'image',
      'author',
      'title',
      'associatedRefs',
      'view',
      'data',
    ])
    expect(result.view).toBe(body.external_view)
    expect(result.data).toBe(token)
    expect(jest.getTimerCount()).toBe(0)
  },
)

test.each([true, false])(
  'cleanup runs in the same JSON continuation (abort first: %s)',
  async abortFirst => {
    let finishFetch!: (value: Response) => void
    let finishJson!: (value: unknown) => void
    const pendingFetch = new Promise<Response>(resolve => {
      finishFetch = resolve
    })
    const pendingJson = new Promise<unknown>(resolve => {
      finishJson = resolve
    })
    const readJson = jest.fn(() => pendingJson)
    jest.mocked(fetch).mockReturnValueOnce(pendingFetch)
    const result = getLinkMeta(uri, 0)
    const signal = jest.mocked(fetch).mock.calls[0]?.[1]?.signal
    jest.advanceTimersByTime(4999)
    expect(signal?.aborted).toBe(false)
    if (abortFirst) {
      jest.advanceTimersByTime(1)
      expect(signal?.aborted).toBe(true)
    } else {
      expect(jest.getTimerCount()).toBe(1)
    }
    finishFetch({json: readJson} as unknown as Response)
    await Promise.resolve()
    expect(readJson).toHaveBeenCalledTimes(1)
    finishJson(body)
    await Promise.resolve()
    expect(jest.getTimerCount()).toBe(0)
    jest.advanceTimersByTime(1)
    expect(signal?.aborted).toBe(abortFirst)
    expect((await result).data).toBe(token)
  },
)

test('raw non-Error and actual Error values keep original fallback/log behavior', async () => {
  const error = new Error('bad response')
  jest
    .mocked(fetch)
    .mockRejectedValueOnce(token)
    .mockRejectedValueOnce(error)
    .mockResolvedValueOnce(response({...body, error: 'proxy error'}))
  expect(await getLinkMeta(uri)).toEqual({
    likelyType: LikelyType.HTML,
    url: uri,
    error: 'Failed to fetch link',
  })
  expect(await getLinkMeta(uri)).toEqual({
    likelyType: LikelyType.HTML,
    url: uri,
    error: 'Error: bad response',
  })
  expect(await getLinkMeta(uri)).toEqual({
    likelyType: LikelyType.HTML,
    url: uri,
    error: 'Error: proxy error',
  })
  expect(console.error).toHaveBeenNthCalledWith(1, token)
  expect(console.error).toHaveBeenNthCalledWith(2, error)
  expect(jest.getTimerCount()).toBe(0)
})

test('fetch-start synchronous throw is caught with original raw identity', async () => {
  const expected = Object.assign(new Error('getter'), {
    RE_EXN_ID: 'NativeFailure',
  })
  expect(
    await getLinkMeta(uri, undefined, () => {
      throw expected
    }),
  ).toMatchObject({error: 'Error: getter'})
  expect(console.error).toHaveBeenCalledWith(expected)
  expect(fetch).not.toHaveBeenCalled()
  expect(jest.getTimerCount()).toBe(0)
})

test('shortlink non-200, success and raw rejection keep exact fetch/log policy', async () => {
  const url = 'https://go.bsky.app/test'
  const fail = response({url: 'ignored'}, 301)
  jest
    .mocked(fetch)
    .mockResolvedValueOnce(fail)
    .mockResolvedValueOnce(response({url: uri}))
    .mockRejectedValueOnce(token)
  expect(await resolveShortLink(url)).toBe(url)
  expect(fail.json).not.toHaveBeenCalled()
  expect(await resolveShortLink(url)).toBe(uri)
  expect(await resolveShortLink(url)).toBe(url)
  expect(mockLog.mock.calls).toEqual([
    ['Failed to resolve short link', {status: 301}],
    ['Failed to resolve short link', {safeMessage: token}],
  ])
  expect(fetch).toHaveBeenCalledTimes(3)
  for (const [request, options] of jest.mocked(fetch).mock.calls)
    expect([request, options]).toEqual([
      url,
      {
        method: 'GET',
        headers: {Accept: 'application/json'},
        signal: expect.any(AbortSignal),
      },
    ])
  expect(jest.getTimerCount()).toBe(0)
  expect(logger.error).toBeDefined()
})
