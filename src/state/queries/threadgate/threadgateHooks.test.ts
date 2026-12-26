import {createElement, type ReactNode} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {com} from '#/lexicons'
import {useToggleReplyVisibilityMutation} from '../threadgate'

const mockCall = jest.fn()
const mockHidden = {
  addHiddenReplyUri: jest.fn(),
  removeHiddenReplyUri: jest.fn(),
}
jest.mock('#/state/session', () => ({
  usePdsClient: () => ({call: mockCall, assertDid: 'did:plc:a'}),
}))
jest.mock('#/state/queries', () => ({STALE: {MINUTES: {ONE: 60000}}}))
jest.mock('#/state/queries/post', () => ({useGetPost: () => jest.fn()}))
jest.mock('#/state/queries/usePostThread/queryCache', () => ({
  useUpdatePostThreadThreadgateQueryCache: () => jest.fn(),
}))
jest.mock('#/state/threadgate-hidden-replies', () => ({
  useThreadgateHiddenReplyUrisAPI: () => mockHidden,
}))

it('rolls back optimistic reply visibility when the actual mutation rejects', async () => {
  const postUri = 'at://did:plc:a/app.bsky.feed.post/anchor'
  const replyUri = 'at://did:plc:a/app.bsky.feed.post/reply'
  const rawReason = Symbol('raw SDK rejection')
  const rejectRaw = jest.fn().mockRejectedValue(rawReason)
  mockCall.mockImplementation((method: unknown) =>
    method === com.atproto.repo.getRecord
      ? Promise.resolve({
          value: {
            $type: 'app.bsky.feed.threadgate',
            post: postUri,
            createdAt: '2026-01-02T03:04:05.000Z',
            allow: [],
            hiddenReplies: [],
          },
        })
      : rejectRaw(),
  )
  const client = new QueryClient({
    defaultOptions: {mutations: {retry: false, gcTime: Infinity}},
  })
  const wrapper = ({children}: {children: ReactNode}) =>
    createElement(QueryClientProvider, {client}, children)
  const hook = renderHook(useToggleReplyVisibilityMutation, {wrapper})
  try {
    await act(async () => {
      await expect(
        hook.result.current.mutateAsync({postUri, replyUri, action: 'hide'}),
      ).rejects.toBe(rawReason)
    })
    await waitFor(() => expect(hook.result.current.isError).toBe(true))
    expect(mockHidden.addHiddenReplyUri).toHaveBeenCalledWith(replyUri)
    expect(mockHidden.removeHiddenReplyUri).toHaveBeenCalledWith(replyUri)
    expect(
      mockHidden.addHiddenReplyUri.mock.invocationCallOrder[0],
    ).toBeLessThan(mockHidden.removeHiddenReplyUri.mock.invocationCallOrder[0])
  } finally {
    hook.unmount()
    client.clear()
  }
})
