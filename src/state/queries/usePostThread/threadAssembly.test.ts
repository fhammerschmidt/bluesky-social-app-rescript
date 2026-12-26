import {
  buildThread,
  getBranch,
} from '#/state/queries/usePostThread/ThreadQueryAssembly'
import {sortAndAnnotateThreadItems} from '#/state/queries/usePostThread/traversal'
import {
  type ApiThreadItem,
  type ThreadItem,
} from '#/state/queries/usePostThread/types'
import {type app} from '#/lexicons'

describe('thread assembly', () => {
  it('includes descendants, not siblings, in inclusive branch boundaries', () => {
    const thread: ApiThreadItem[] = [0, 1, 2, 3, 2, 1].map(depth => ({
      uri: 'at://did:plc:alice/app.bsky.feed.post/1',
      depth,
      value: {$type: 'app.bsky.unspecced.defs#threadItemNotFound'},
    }))
    expect(getBranch(thread, 1, 1)).toEqual({start: 1, end: 4, length: 3})
    expect(getBranch(thread, 4, 2)).toEqual({start: 4, end: 4, length: 0})
  })

  it('preserves memoized row and callback references without mutating input', () => {
    const row: ThreadItem = {
      type: 'threadPostNotFound',
      key: 'anchor',
      uri: 'at://did:plc:alice/app.bsky.feed.post/1',
      depth: 0,
      value: {$type: 'app.bsky.unspecced.defs#threadItemNotFound'},
    }
    const threadItems = [row]
    const showOtherItems = jest.fn()
    const result = buildThread({
      threadItems,
      otherThreadItems: [],
      serverOtherThreadItems: [],
      isLoading: false,
      hasSession: true,
      otherItemsVisible: false,
      hasOtherThreadItems: true,
      showOtherItems,
    })
    expect(result[0]).toBe(row)
    expect(result[1]).toEqual({
      type: 'showOtherReplies',
      key: 'showOtherReplies',
      onPress: showOtherItems,
    })
    expect(threadItems).toEqual([row])
  })
})

it('annotates visible replies and separates threadgate-hidden branches', () => {
  const author = {did: 'did:web:alice.test', handle: 'alice.test'} as const
  const rootUri = 'at://did:web:alice.test/app.bsky.feed.post/anchor'
  const replyUri = 'at://did:web:alice.test/app.bsky.feed.post/reply'
  const hiddenUri = 'at://did:web:alice.test/app.bsky.feed.post/hidden'
  const cid = 'bafyreicl6ujc6ncfktctxxroxognfn7d2fqavvrryoc2lv6m4i6hpbkfti'
  const makePost = (
    uri: app.bsky.feed.defs.PostView['uri'],
    replyCount: number,
  ): app.bsky.feed.defs.PostView => ({
    uri,
    cid,
    author,
    replyCount,
    indexedAt: '2026-01-01T00:00:00.000Z',
    record: {
      $type: 'app.bsky.feed.post',
      text: 'hello',
      createdAt: '2026-01-01T00:00:00.000Z',
      ...(uri === rootUri
        ? {}
        : {reply: {root: {uri: rootUri, cid}, parent: {uri: rootUri, cid}}}),
    },
  })
  const posts = [
    makePost(rootUri, 2),
    makePost(replyUri, 2),
    makePost(hiddenUri, 0),
  ]
  const thread: ApiThreadItem[] = posts.map((post, index) => ({
    uri: post.uri,
    depth: index === 0 ? 0 : 1,
    value: {
      $type: 'app.bsky.unspecced.defs#threadItemPost',
      post,
      moreParents: false,
      moreReplies: index === 1 ? 2 : 0,
      opThread: false,
      hiddenByThreadgate: false,
      mutedByViewer: false,
    },
  }))
  const result = sortAndAnnotateThreadItems(thread, {
    view: 'tree',
    threadgateHiddenReplies: new Set([hiddenUri]),
    moderationOpts: {
      userDid: 'did:web:viewer.test',
      prefs: {
        adultContentEnabled: false,
        labels: {},
        labelers: [],
        mutedWords: [],
        hiddenPosts: [],
      },
    },
  })
  expect(result.threadItems.map(row => row.type)).toEqual([
    'threadPost',
    'threadPost',
    'readMore',
  ])
  expect(result.threadItems[1]).toMatchObject({
    uri: replyUri,
    ui: {isLastChild: true, precedesChildReadMore: true},
  })
  expect(result.otherThreadItems).toMatchObject([
    {type: 'threadPost', uri: hiddenUri, isBlurred: true},
  ])
  const reply = result.threadItems[1]
  expect(reply.type === 'threadPost' && reply.value.post).toBe(posts[1])
})
