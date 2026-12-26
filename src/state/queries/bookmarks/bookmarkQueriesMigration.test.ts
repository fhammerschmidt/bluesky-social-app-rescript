import {QueryClient} from '@tanstack/react-query'
import {renderHook} from '@testing-library/react-native'

import {useBookmarkMutation} from './useBookmarkMutation'
import {
  createBookmarksQueryKey,
  findAllPostsInQueryData,
  optimisticallyDeleteBookmark,
  optimisticallySaveBookmark,
  truncateAndInvalidate,
} from './useBookmarksQuery'

const uri = 'at://did:plc:abc/app.bsky.feed.post/p'
const marker = {value: 'result'}
const mockFailure = new Error('mutation failure')
const mockEvents: unknown[][] = []
let mockQC: unknown
let mockReject = false
const mockClient = {
  call(_method: unknown, params: unknown) {
    mockEvents.push(['call', this === mockClient, params])
    return mockReject ? Promise.reject(mockFailure) : Promise.resolve(marker)
  },
}
const mockUpdate = (qc: unknown, uri: unknown, patch: unknown) =>
  mockEvents.push(['shadow', qc === mockQC, uri, patch])
jest.mock('@tanstack/react-query', () => ({
  ...jest.requireActual<typeof import('@tanstack/react-query')>(
    '@tanstack/react-query',
  ),
  useMutation: (o: unknown) => o,
  useQueryClient: () => mockQC,
}))
jest.mock('#/state/session', () => ({useAppviewClient: () => mockClient}))
jest.mock('#/state/cache/postShadow', () => ({
  updatePostShadow: (qc: unknown, uri: unknown, patch: unknown) =>
    mockUpdate(qc, uri, patch),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...a: unknown[]) => mockEvents.push(['error', ...a])},
}))

const makePost = () => ({
  $type: 'app.bsky.feed.defs#postView',
  uri,
  cid: 'cid',
  author: {did: 'did:plc:abc', handle: 'a.test'},
  record: {$type: 'app.bsky.feed.post', text: 'main'},
  indexedAt: '2020-01-01T00:00:00.000Z',
})

const tracked = (label: string, values: unknown[], trace: string[]) => ({
  [Symbol.iterator]() {
    trace.push(`${label}.iterator`)
    let index = 0
    return {
      next() {
        return index < values.length
          ? {value: values[index++], done: false}
          : {value: undefined, done: true}
      },
      return() {
        trace.push(`${label}.return`)
        return {value: undefined, done: true}
      },
    }
  },
})

function generatorFixture(trace: string[]) {
  const post = makePost()
  Object.defineProperty(post, 'embed', {
    get() {
      trace.push('embed')
      return undefined
    },
  })
  const bookmark = {
    get item() {
      trace.push('item')
      return post
    },
  }
  const page = {bookmarks: tracked('bookmarks', [bookmark], trace)}
  const data = {pages: tracked('pages', [page], trace)}
  const entry = Object.defineProperties([['bookmarks'], data], {
    '0': {
      get() {
        trace.push('queryKey')
        return ['bookmarks']
      },
    },
    '1': {
      get() {
        trace.push('queryData')
        return data
      },
    },
  })
  const qc = {
    getQueriesData() {
      trace.push('queryDatas')
      return tracked('queries', [entry], trace)
    },
  }
  return {qc, post}
}

test('bookmark generator is lazy and closes nested iterators on return and throw', () => {
  for (const shouldThrow of [false, true]) {
    const trace: string[] = []
    const {qc, post} = generatorFixture(trace)
    const iterator = findAllPostsInQueryData(qc as never, uri)
    expect(trace).toEqual([])
    expect(iterator.next().value).toBe(post)
    expect(trace).toContain('queryKey')
    expect(trace).not.toContain('embed')
    if (shouldThrow) {
      const failure = new Error('stop')
      let received: unknown
      try {
        iterator.throw(failure)
      } catch (error) {
        received = error
      }
      expect(received).toBe(failure)
    } else {
      expect(iterator.return(undefined)).toEqual({done: true, value: undefined})
    }
    expect(trace.slice(-3)).toEqual([
      'bookmarks.return',
      'pages.return',
      'queries.return',
    ])
    expect(iterator.next()).toEqual({done: true, value: undefined})
    expect(trace).not.toContain('embed')
  }
})

test('real QueryClient retains the saved SDK post and unaffected pages', async () => {
  const qc = new QueryClient()
  const key = createBookmarksQueryKey()
  const post = makePost()
  delete (post as {$type?: string}).$type
  const first = {bookmarks: [], cursor: 'next'}
  const second = {bookmarks: [], cursor: 'last'}
  qc.setQueryData(key, {
    pages: [first, second],
    pageParams: [undefined, 'next'],
    extra: 'kept',
  })
  await optimisticallySaveBookmark(qc, post as never)
  const saved = qc.getQueryData(key) as {
    pages: {bookmarks: {item: unknown}[]}[]
    extra: string
  }
  expect(saved.pages[0].bookmarks[0].item).toBe(post)
  expect(post.$type).toBe('app.bsky.feed.defs#postView')
  expect(saved.pages[1]).toBe(second)
  expect(saved.extra).toBe('kept')
  await optimisticallyDeleteBookmark(qc, {uri})
  const deleted = qc.getQueryData(key) as typeof saved
  expect(deleted.pages[0].bookmarks).toEqual([])
  await truncateAndInvalidate(qc)
  expect(qc.getQueryData(key)).toEqual({
    pageParams: [undefined],
    pages: [first],
  })
  qc.clear()
})

test('mutation rolls the shadow back and suppresses only actual network failures', async () => {
  mockEvents.length = 0
  mockQC = {setQueriesData: () => []}
  mockReject = true
  const screen = renderHook(useBookmarkMutation)
  const options = screen.result.current as unknown as {
    mutationFn: (args: unknown) => Promise<unknown>
    onError: (reason: unknown, args: unknown) => unknown
  }
  const args = {action: 'create', post: makePost()}
  await expect(options.mutationFn(args)).rejects.toBe(mockFailure)
  expect(mockEvents).toEqual([
    ['shadow', true, uri, {bookmarked: true}],
    ['call', true, {uri, cid: 'cid'}],
  ])
  mockEvents.length = 0
  expect(options.onError(new Error('failed to fetch'), args)).toBeUndefined()
  expect(mockEvents).toEqual([['shadow', true, uri, {bookmarked: false}]])
  mockEvents.length = 0
  options.onError(mockFailure, args)
  expect(mockEvents).toEqual([
    ['shadow', true, uri, {bookmarked: false}],
    [
      'error',
      'bookmark mutation failed',
      {bookmarkAction: 'create', safeMessage: mockFailure},
    ],
  ])
  screen.unmount()
  mockReject = false
})
