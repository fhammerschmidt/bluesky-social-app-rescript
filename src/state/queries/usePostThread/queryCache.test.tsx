import {type ReactNode} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import {updatePostShadow} from '#/state/cache/postShadow'
import {findAllPostsInQueryData as findAllPostsInBookmarksQueryData} from '#/state/queries/bookmarks/useBookmarksQuery'
import {
  findAllPostsInQueryData as findAllPostsInExploreFeedPreviewsQueryData,
  findPostNumberingInQueryData as findPostNumberingInExploreFeedPreviewsQueryData,
} from '#/state/queries/explore-feed-previews'
import {findAllPostsInQueryData as findAllPostsInNotifsQueryData} from '#/state/queries/notifications/grouped'
import {
  findAllPostsInQueryData as findAllPostsInFeedQueryData,
  findPostNumberingInQueryData as findPostNumberingInFeedQueryData,
} from '#/state/queries/post-feed'
import {findAllPostsInQueryData as findAllPostsInQuoteQueryData} from '#/state/queries/post-quotes'
import {findAllPostsInQueryData as findAllPostsInSearchQueryData} from '#/state/queries/search-posts-v2'
import {PostThreadContextProvider} from '#/state/queries/usePostThread/context'
import {
  createPostThreadOtherQueryKey,
  createPostThreadQueryKey,
} from '#/state/queries/usePostThread/ThreadQueryKeys'
import {type app} from '#/lexicons'
import {
  createCacheMutator,
  findAllPostsInQueryData,
  findAllProfilesInQueryData,
  getThreadPlaceholder,
  useUpdatePostThreadThreadgateQueryCache,
} from './queryCache'
import {fetch as fetchThread, placeholderData, select} from './ThreadQueryFetch'

jest.mock('#/state/cache/postShadow', () => ({
  dangerousGetPostShadow: jest.fn(),
  updatePostShadow: jest.fn(),
}))
jest.mock('#/state/queries/bookmarks/useBookmarksQuery', () => ({
  findAllPostsInQueryData: jest.fn(),
}))
jest.mock('#/state/queries/explore-feed-previews', () => ({
  findAllPostsInQueryData: jest.fn(),
  findPostNumberingInQueryData: jest.fn(),
}))
jest.mock('#/state/queries/notifications/grouped', () => ({
  findAllPostsInQueryData: jest.fn(),
}))
jest.mock('#/state/queries/post-feed', () => ({
  findAllPostsInQueryData: jest.fn(),
  findPostNumberingInQueryData: jest.fn(),
}))
jest.mock('#/state/queries/post-quotes', () => ({
  findAllPostsInQueryData: jest.fn(),
}))
jest.mock('#/state/queries/search-posts-v2', () => ({
  findAllPostsInQueryData: jest.fn(),
}))
jest.mock('#/state/queries/usePostThread', () => ({
  usePostThreadContext: jest.requireActual<
    typeof import('#/state/queries/usePostThread/context')
  >('#/state/queries/usePostThread/context').usePostThreadContext,
}))

const finders = [
  findAllPostsInBookmarksQueryData,
  findAllPostsInExploreFeedPreviewsQueryData,
  findAllPostsInNotifsQueryData,
  findAllPostsInFeedQueryData,
  findAllPostsInQuoteQueryData,
  findAllPostsInSearchQueryData,
]

function post(uri: string, likeCount: number) {
  return {
    $type: 'app.bsky.feed.defs#postView',
    uri,
    likeCount,
  } as app.bsky.feed.defs.PostView
}

describe('getThreadPlaceholder', () => {
  const queryClient = new QueryClient()

  beforeEach(() => {
    jest.resetAllMocks()
    for (const finder of finders) {
      jest.mocked(finder).mockImplementation(function* () {})
    }
    jest.mocked(findPostNumberingInFeedQueryData).mockReturnValue(undefined)
    jest
      .mocked(findPostNumberingInExploreFeedPreviewsQueryData)
      .mockReturnValue(undefined)
  })

  it('combines feed numbering with the preferred cached post', () => {
    const uri = 'at://did:plc:alice/app.bsky.feed.post/1'
    const notificationPost = post(uri, 4)
    const feedPost = post(uri, 1)
    jest.mocked(findPostNumberingInFeedQueryData).mockReturnValue({
      opThreadPostIndex: 2,
      opThreadPostCount: 4,
    })
    jest.mocked(findAllPostsInNotifsQueryData).mockImplementation(function* () {
      yield notificationPost
      return undefined
    })
    jest.mocked(findAllPostsInFeedQueryData).mockImplementation(function* () {
      yield feedPost
      return undefined
    })

    const placeholder = getThreadPlaceholder(queryClient, uri)

    expect(placeholder?.value).toMatchObject({
      post: notificationPost,
      opThread: true,
      opThreadPostIndex: 2,
      opThreadPostCount: 4,
    })
  })

  it('carries live cached known likers into the fetched anchor and preserves query metadata', async () => {
    const uri = 'at://did:plc:alice/app.bsky.feed.post/1'
    const knownLikers = {
      count: 1,
      actors: [{did: 'did:plc:liker', handle: 'liker.test'} as const],
    }
    const cachedPost = {...post(uri, 3), viewer: {knownLikers}}
    jest.mocked(findAllPostsInFeedQueryData).mockImplementation(function* () {
      yield cachedPost
      return undefined
    })
    expect(placeholderData(queryClient, uri)?.thread[0].value).toMatchObject({
      post: cachedPost,
    })
    const fetchedPost = {
      ...post(uri, 3),
      viewer: {like: 'at://did:plc:alice/app.bsky.feed.like/1'},
    }
    const row = {
      uri,
      depth: 0,
      value: {
        $type: 'app.bsky.unspecced.defs#threadItemPost',
        post: fetchedPost,
      },
    }
    const call = jest.fn(() =>
      Promise.resolve({thread: [row], hasOtherReplies: true}),
    )
    const client = {call} as unknown as Parameters<typeof fetchThread>[1]
    const meta = {hasOtherReplies: false, other: 'retained'}
    const context = {
      client: queryClient,
      queryKey: ['post-thread-v2'],
      signal: new AbortController().signal,
      meta,
    }
    const result = await fetchThread(
      queryClient,
      client,
      uri,
      'linear',
      10,
      'top',
      context,
    )
    expect(result.thread[0]).toBe(row)
    expect(fetchedPost.viewer).toMatchObject({
      like: 'at://did:plc:alice/app.bsky.feed.like/1',
      knownLikers,
    })
    expect(
      (fetchedPost.viewer as {knownLikers?: typeof knownLikers}).knownLikers,
    ).toBe(knownLikers)
    expect(context.meta).toBe(meta)
    expect(meta.hasOtherReplies).toBe(true)
    expect(select(result)).toBe(result)
    expect(call.mock.calls).toHaveLength(1)
  })

  it('keeps non-numbered placeholders out of the OP thread', () => {
    const uri = 'at://did:plc:alice/app.bsky.feed.post/1'
    jest.mocked(findAllPostsInFeedQueryData).mockImplementation(function* () {
      yield post(uri, 1)
      return undefined
    })

    const placeholder = getThreadPlaceholder(queryClient, uri)

    expect(placeholder?.value).toMatchObject({opThread: false})
    expect(placeholder?.value).not.toHaveProperty('opThreadPostIndex')
    expect(placeholder?.value).not.toHaveProperty('opThreadPostCount')
  })
})

it('yields the live cached author and liked post before reading its embed', () => {
  const queryClient = new QueryClient()
  const uri = 'at://did:plc:alice/app.bsky.feed.post/1'
  const did = 'did:plc:alice'
  const author = {did, handle: 'alice.test'} as const
  const liker = {did, handle: 'liked.test'} as const
  const readEmbed = jest.fn(() => undefined)
  const cachedPost = {
    ...post(uri, 3),
    author,
    viewer: {knownLikers: {count: 1, actors: [liker]}},
    get embed() {
      return readEmbed()
    },
  }
  queryClient.setQueryData<app.bsky.unspecced.getPostThreadV2.$OutputBody>(
    ['post-thread-v2', {anchor: uri, view: 'tree'}],
    {
      hasOtherReplies: false,
      thread: [
        {
          uri,
          depth: 0,
          value: {
            $type: 'app.bsky.unspecced.defs#threadItemPost',
            post: cachedPost,
            moreParents: false,
            moreReplies: 0,
            opThread: false,
            hiddenByThreadgate: false,
            mutedByViewer: false,
          },
        },
      ],
    },
  )
  readEmbed.mockClear()
  const posts = findAllPostsInQueryData(queryClient, uri)
  expect(posts.next().value).toBe(cachedPost)
  posts.return()
  const profiles = findAllProfilesInQueryData(queryClient, did)
  expect(profiles.next().value).toBe(author)
  expect(profiles.next().value).toBe(liker)
  profiles.return()
  expect(readEmbed).not.toHaveBeenCalled()
  queryClient.clear()
})

it('updates the shared raw cached post and inserts a reply into both queries', () => {
  const queryClient = new QueryClient()
  const uri = 'at://did:plc:alice/app.bsky.feed.post/1'
  const replyUri = 'at://did:plc:alice/app.bsky.feed.post/2'
  const author = {did: 'did:plc:alice', handle: 'alice.test'} as const
  const parent = {...post(uri, 0), replyCount: 0, author}
  const item = (
    post: app.bsky.feed.defs.PostView,
  ): app.bsky.unspecced.getPostThreadV2.ThreadItem => ({
    uri: post.uri,
    depth: 0,
    value: {
      $type: 'app.bsky.unspecced.defs#threadItemPost',
      post,
      moreParents: false,
      moreReplies: 0,
      opThread: false,
      hiddenByThreadgate: false,
      mutedByViewer: false,
    },
  })
  const postThreadQueryKey = createPostThreadQueryKey({
    sort: 'oldest',
    anchor: uri,
    view: 'tree',
  })
  const postThreadOtherQueryKey = createPostThreadOtherQueryKey({anchor: uri})
  const root = item(parent)
  queryClient.setQueryData(postThreadQueryKey, {
    thread: [root],
    hasOtherReplies: false,
  })
  queryClient.setQueryData(postThreadOtherQueryKey, {thread: [root]})
  jest.mocked(updatePostShadow).mockClear()
  const reply = item({...post(replyUri, 0), author})
  createCacheMutator({
    queryClient,
    postThreadQueryKey,
    postThreadOtherQueryKey,
    params: {view: 'tree', below: 4},
  }).insertReplies(uri, [reply])
  expect(parent.replyCount).toBe(2)
  expect(reply.depth).toBe(1)
  expect(updatePostShadow).toHaveBeenCalledTimes(2)
  for (const key of [postThreadQueryKey, postThreadOtherQueryKey]) {
    const cached = queryClient.getQueryData<{
      thread: app.bsky.unspecced.getPostThreadV2.ThreadItem[]
    }>(key)
    expect(cached?.thread[0]).toBe(root)
    expect(cached?.thread[1]).toBe(reply)
  }
  queryClient.clear()
})

it('copies only anchor rows when applying a threadgate through the real context', () => {
  const queryClient = new QueryClient()
  const uri = 'at://did:plc:alice/app.bsky.feed.post/1'
  const context = {
    postThreadQueryKey: createPostThreadQueryKey({
      anchor: uri,
      sort: 'oldest',
      view: 'tree',
    }),
    postThreadOtherQueryKey: createPostThreadOtherQueryKey({anchor: uri}),
  }
  const root = {
    uri,
    depth: 0,
    value: {
      $type: 'app.bsky.unspecced.defs#threadItemPost',
      post: post(uri, 0),
      moreParents: false,
      moreReplies: 0,
      opThread: false,
      hiddenByThreadgate: false,
      mutedByViewer: false,
    },
  } satisfies app.bsky.unspecced.getPostThreadV2.ThreadItem
  const child = {
    ...root,
    uri: 'at://did:plc:alice/app.bsky.feed.post/2',
    depth: 1,
  }
  queryClient.setQueryData(context.postThreadQueryKey, {
    thread: [root, child],
    hasOtherReplies: false,
  })
  const wrapper = ({children}: {children: ReactNode}) => (
    <QueryClientProvider client={queryClient}>
      <PostThreadContextProvider context={context}>
        {children}
      </PostThreadContextProvider>
    </QueryClientProvider>
  )
  const hook = renderHook(useUpdatePostThreadThreadgateQueryCache, {wrapper})
  const gate: app.bsky.feed.defs.ThreadgateView = {record: {test: true}}
  act(() => hook.result.current(gate))
  const cached = queryClient.getQueryData<{thread: (typeof root)[]}>(
    context.postThreadQueryKey,
  )
  expect(cached?.thread[0]).not.toBe(root)
  expect(cached?.thread[0].value.post.threadgate).toBe(gate)
  expect(root.value.post.threadgate).toBeUndefined()
  expect(cached?.thread[1]).toBe(child)
  hook.unmount()
  queryClient.clear()
})
