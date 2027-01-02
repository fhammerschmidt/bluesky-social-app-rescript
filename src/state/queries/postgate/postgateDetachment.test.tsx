import {type ReactNode} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import {type app, com} from '#/lexicons'
import {useToggleQuoteDetachmentMutation} from '../postgate'
import {createEmbedRecordView} from './PostgateEmbeds'

const mockCall = jest.fn()
const mockUpdate = jest.fn<
  void,
  [unknown, string, {embed: app.bsky.feed.defs.PostView['embed']}]
>()
jest.mock('#/state/session', () => ({
  usePdsClient: () => ({call: mockCall, assertDid: 'did:plc:a'}),
}))
jest.mock('#/state/queries/PostQueries', () =>
  jest.requireMock<typeof import('#/state/queries/post')>(
    '#/state/queries/post',
  ),
)
jest.mock('#/state/queries/post', () => ({useGetPosts: () => jest.fn()}))
jest.mock('#/state/queries/QueryTiming', () => ({thirtySeconds: 30000}))
jest.mock('#/state/cache/postShadow', () => ({
  updatePostShadow: (...args: Parameters<typeof mockUpdate>) =>
    mockUpdate(...args),
}))
jest.mock('#/logger', () => ({logger: {error: jest.fn()}}))

it('restores the original quote embed identity when an optimistic detachment rejects', async () => {
  const quote: app.bsky.feed.defs.PostView = {
    uri: 'at://did:plc:a/app.bsky.feed.post/quote',
    cid: 'bafypost',
    author: {did: 'did:plc:a', handle: 'alice.test'},
    record: {text: 'quote'},
    indexedAt: '2024-01-01T00:00:00Z',
  }
  const embed = {
    ...createEmbedRecordView({post: quote}),
    $type: 'app.bsky.embed.record#view' as const,
  }
  const post: app.bsky.feed.defs.PostView = {
    ...quote,
    uri: 'at://did:plc:a/app.bsky.feed.post/anchor',
    embed,
  }
  mockUpdate.mockImplementation(
    (
      _client: unknown,
      _uri: string,
      patch: {embed: app.bsky.feed.defs.PostView['embed']},
    ) => {
      post.embed = patch.embed
    },
  )
  const failure = Symbol('raw SDK failure')
  const reject = jest.fn().mockRejectedValue(failure)
  mockCall.mockImplementation((method: unknown) =>
    method === com.atproto.repo.putRecord ? reject() : Promise.resolve({}),
  )
  const client = new QueryClient({
    defaultOptions: {mutations: {gcTime: Infinity, retry: false}},
  })
  const wrapper = ({children}: {children: ReactNode}) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  const hook = renderHook(useToggleQuoteDetachmentMutation, {wrapper})
  try {
    await act(async () => {
      await expect(
        hook.result.current.mutateAsync({
          post,
          quoteUri: quote.uri,
          action: 'detach',
        }),
      ).rejects.toBe(failure)
    })
    expect(mockUpdate).toHaveBeenCalledTimes(2)
    expect(mockUpdate.mock.calls[0][2]).toMatchObject({
      embed: {
        record: {$type: 'app.bsky.embed.record#viewDetached', uri: quote.uri},
      },
    })
    expect(mockUpdate.mock.calls[1][2].embed).toBe(embed)
    expect(post.embed).toBe(embed)
  } finally {
    hook.unmount()
    client.clear()
  }
})
