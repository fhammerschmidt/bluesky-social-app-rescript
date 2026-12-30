import {type ReactNode} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import {usePrefetchPostInteractionSettings} from './PostInteractionPrefetch'

const mockGetRecord = jest.fn()
const mockGetPost = jest.fn()
const mockPdsClient = {}
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({logger: {error: jest.fn()}}),
}))
jest.mock('#/state/session', () => ({usePdsClient: () => mockPdsClient}))
jest.mock('#/state/queries/QueryTiming', () => ({thirtySeconds: 30000}))
jest.mock('#/state/queries/PostQueries', () =>
  jest.requireMock<typeof import('#/state/queries/post')>(
    '#/state/queries/post',
  ),
)
jest.mock('#/state/queries/post', () => ({useGetPost: () => mockGetPost}))
jest.mock('#/state/queries/postgate', () => ({
  createPostgateQueryKey: (uri: string) => ['postgate-record', uri],
  getPostgateRecord: (input: unknown) => mockGetRecord(input),
}))
jest.mock('#/state/queries/threadgate', () => ({
  createThreadgateViewQueryKey: (uri: string) => ['threadgate-view', uri],
}))

it('prefetches absent postgate as null and the actual threadgate view into the two cache entries', async () => {
  const postUri = 'at://did:plc:a/app.bsky.feed.post/reply'
  const rootPostUri = 'at://did:plc:a/app.bsky.feed.post/root'
  const threadgate = {record: {allow: []}}
  mockGetRecord.mockResolvedValue(undefined)
  mockGetPost.mockResolvedValue({threadgate})
  const client = new QueryClient({
    defaultOptions: {queries: {gcTime: Infinity, retry: false}},
  })
  const wrapper = ({children}: {children: ReactNode}) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  const hook = renderHook(
    () => usePrefetchPostInteractionSettings({postUri, rootPostUri}),
    {wrapper},
  )
  try {
    await act(async () => {
      await hook.result.current()
    })
    expect(client.getQueryState(['postgate-record', postUri])?.status).toBe(
      'success',
    )
    expect(client.getQueryData(['postgate-record', postUri])).toBeNull()
    expect(client.getQueryData(['threadgate-view', rootPostUri])).toBe(
      threadgate,
    )
    expect(mockGetRecord).toHaveBeenCalledWith({
      pdsClient: mockPdsClient,
      postUri,
    })
    expect(mockGetPost).toHaveBeenCalledWith({uri: rootPostUri})
  } finally {
    hook.unmount()
    client.clear()
  }
})
