import {QueryClient} from '@tanstack/react-query'

import type * as PostShadow from '#/state/cache/postShadow'
import {type app} from '#/lexicons'

type Post = app.bsky.feed.defs.PostView
const queryClient = new QueryClient()
const uri = 'at://did:plc:a/app.bsky.feed.post/1' as Post['uri']
const walkers = [
  '#/state/queries/LegacyPostFeedCache',
  '#/state/queries/notifications/grouped',
  '#/state/queries/usePostThread/queryCache',
  '#/state/queries/search-posts-v2',
  '#/state/queries/QuoteQueryCache',
  '#/state/queries/explore-feed-previews',
  '#/state/queries/bookmarks/useBookmarksQuery',
]
let cachedGroups: Iterable<Post>[] = []
const trace: unknown[][] = []
for (const [index, path] of walkers.entries()) {
  jest.doMock(path, () => ({
    findAllPostsInQueryData: () => {
      trace.push(['cache', index])
      return cachedGroups[index] ?? []
    },
  }))
}
const shadow = require('#/state/cache/postShadow') as typeof PostShadow
const symbol = Symbol('open field')
const makePost = (fields: Record<string, unknown> = {}): Post =>
  ({
    $type: 'app.bsky.feed.defs#postView',
    uri,
    cid: 'cid',
    author: {did: 'did:plc:a', handle: 'a.test'},
    record: {
      $type: 'app.bsky.feed.post',
      text: 'hello',
      createdAt: '2026-01-01T00:00:00.000Z',
    },
    indexedAt: '',
    ...fields,
  }) as unknown as Post

test('updates distinct raw cache identities, preserves open fields, and applies the optimistic edit/counts', () => {
  const raw = {marker: true}
  const first = makePost({
    likeCount: 0,
    repostCount: 2,
    bookmarkCount: 1,
    replyCount: 4,
    viewer: {repost: 'old', bookmarked: true, [symbol]: raw},
    [symbol]: raw,
  })
  const second = makePost()
  cachedGroups = [[first], [second]]
  expect(shadow.getShadowedPost(first)).toBe(first)
  const edit = {
    cid: 'next',
    record: {
      $type: 'app.bsky.feed.post',
      text: 'edited',
      createdAt: '2026-01-01T00:00:00.000Z',
    },
    editedAt: '2026-01-01T00:00:00.000Z',
    embed: undefined,
  } as NonNullable<PostShadow.PostShadow['edit']>
  shadow.updatePostShadow(queryClient, uri, {
    likeUri: 'pending',
    repostUri: undefined,
    bookmarked: false,
    pinned: undefined,
    optimisticReplyCount: 0,
    edit,
  })
  const edited = shadow.getShadowedPost(first)
  if (typeof edited === 'symbol') throw Error('unexpected tombstone')
  expect(edited).not.toBe(first)
  expect(edited).toMatchObject({
    likeCount: 1,
    repostCount: 1,
    bookmarkCount: 0,
    replyCount: 0,
    viewer: {like: 'pending', bookmarked: false},
  })
  expect(edited.viewer?.repost).toBeUndefined()
  expect((edited as unknown as Record<symbol, unknown>)[symbol]).toBe(raw)
  expect((edited.viewer as unknown as Record<symbol, unknown>)[symbol]).toBe(
    raw,
  )
  expect(edited.record).toBe(edit.record)
  expect(shadow.dangerousGetPostShadow(second)?.edit).toBe(edit)
  shadow.updatePostShadow(queryClient, uri, {isDeleted: true})
  expect(shadow.getShadowedPost(first)).toBe(shadow.POST_TOMBSTONE)
  expect(shadow.getShadowedPost(second)).toBe(shadow.POST_TOMBSTONE)
})

test('lazy traversal writes prior raw objects, closes the native iterator once, and stops on a raw failure', () => {
  trace.length = 0
  const first = makePost(),
    second = makePost(),
    later = makePost()
  const failure = {reason: Symbol('raw failure')}
  let next = 0,
    reads = 0
  const iterator = {
    next() {
      trace.push(['next', next])
      return {done: false as const, value: [first, second][next++]}
    },
    return(this: unknown) {
      trace.push(['close', this === iterator])
      return {done: true as const, value: undefined}
    },
  }
  cachedGroups = [
    {
      [Symbol.iterator]() {
        return iterator
      },
    },
    [later],
  ]
  const patch = {
    get pinned() {
      if (reads++ === 1) {
        // oxlint-disable-next-line typescript/only-throw-error -- exact arbitrary callback failure identity
        throw failure
      }
      return true
    },
  }
  let error: unknown
  try {
    shadow.updatePostShadow(queryClient, uri, patch)
  } catch (e) {
    error = e
  }
  expect(error).toBe(failure)
  expect(shadow.dangerousGetPostShadow(first)).toEqual({pinned: true})
  expect(shadow.dangerousGetPostShadow(second)).toBeUndefined()
  expect(shadow.dangerousGetPostShadow(later)).toBeUndefined()
  expect(trace).toEqual([
    ['cache', 0],
    ['next', 0],
    ['next', 1],
    ['close', true],
  ])
})

test('retains the input record subtype unless the SDK post discriminator selects a new record', () => {
  const old = {
    $type: 'app.bsky.feed.post',
    text: 'old',
    createdAt: '2026-01-01T00:00:00.000Z',
  } as const
  const next = {
    $type: 'app.bsky.feed.post',
    text: 'edited',
    createdAt: '2026-01-01T00:00:00.000Z',
  } as const
  let reads = 0
  const post = makePost()
  Object.defineProperty(post, 'record', {
    get() {
      reads++
      return next
    },
  })
  expect(
    shadow.getShadowedPostRecord(post as PostShadow.Shadow<Post>, old),
  ).toBe(next)
  expect(reads).toBe(3)
})
