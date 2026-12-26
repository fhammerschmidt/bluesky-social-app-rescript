import {type ReactNode} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {type app, com} from '#/lexicons'
import {
  createPostgateQueryKey,
  usePostgateQuery,
  useWritePostgateMutation,
} from '../postgate'
import {createPostgateRecord} from './PostgatePolicy'

const mockCall = jest.fn()
jest.mock('#/state/session', () => ({
  usePdsClient: () => ({call: mockCall, assertDid: 'did:plc:a'}),
}))
jest.mock('#/state/queries', () => ({STALE: {SECONDS: {THIRTY: 30000}}}))
jest.mock('#/state/queries/post', () => ({useGetPosts: () => jest.fn()}))
jest.mock('#/state/cache/postShadow', () => ({updatePostShadow: jest.fn()}))
jest.mock('#/logger', () => ({logger: {error: jest.fn()}}))

it('caches a missing postgate as null and invalidates the active query after writing', async () => {
  const postUri = 'at://did:plc:a/app.bsky.feed.post/anchor'
  let stored: app.bsky.feed.postgate.Main | undefined
  mockCall.mockImplementation(
    (method: unknown, params: {record?: app.bsky.feed.postgate.Main}) => {
      if (method === com.atproto.repo.putRecord) stored = params.record
      return Promise.resolve({value: stored})
    },
  )
  const client = new QueryClient({
    defaultOptions: {
      queries: {retry: false, gcTime: Infinity},
      mutations: {retry: false, gcTime: Infinity},
    },
  })
  const wrapper = ({children}: {children: ReactNode}) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  const hook = renderHook(
    () => ({
      query: usePostgateQuery({postUri}),
      mutation: useWritePostgateMutation(),
    }),
    {wrapper},
  )
  try {
    await waitFor(() => expect(hook.result.current.query.isSuccess).toBe(true))
    expect(hook.result.current.query.data).toBeNull()
    expect(client.getQueryData(createPostgateQueryKey(postUri))).toBeNull()
    const postgate = createPostgateRecord({post: postUri, embeddingRules: []})
    await act(async () => {
      await hook.result.current.mutation.mutateAsync({postUri, postgate})
    })
    await waitFor(() =>
      expect(hook.result.current.query.data).toEqual(postgate),
    )
    expect(client.getQueryData(createPostgateQueryKey(postUri))).toEqual(
      postgate,
    )
  } finally {
    hook.unmount()
    client.clear()
  }
})
