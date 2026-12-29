import {type PropsWithChildren} from 'react'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import {type app, com} from '#/lexicons'
import {
  type EditPostInput,
  PostChangedError,
  useEditPostMutation,
} from './useEditPostMutation'

const mockCall = jest.fn<Promise<unknown>, [unknown, unknown]>()
const mockPds = {call: mockCall}
const mockAppview = {call: jest.fn()}
jest.mock('#/state/session', () => ({
  usePdsClient: () => mockPds,
  useAppviewClient: () => mockAppview,
}))
jest.mock('#/lib/api/PostPublishMedia', () => ({resolveRT: jest.fn()}))
jest.mock('#/state/cache/postShadow', () => ({updatePostShadow: jest.fn()}))

const post = {
  uri: 'at://did:plc:user/app.bsky.feed.post/3k4example',
  cid: 'composer-cid',
  record: {$type: 'app.bsky.feed.post', text: 'original'},
} as unknown as app.bsky.feed.defs.PostView
const input: EditPostInput = {
  post,
  richtext: undefined,
  alts: [],
  labels: [],
  langs: [],
}

async function runMutation() {
  const client = new QueryClient({defaultOptions: {mutations: {retry: false}}})
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  const hook = renderHook(() => useEditPostMutation(), {wrapper})
  let failure: unknown
  await act(async () => {
    try {
      await hook.result.current.mutateAsync(input)
    } catch (reason) {
      failure = reason
    }
  })
  hook.unmount()
  client.clear()
  return failure
}

beforeEach(() => {
  mockCall.mockReset()
  mockAppview.call.mockClear()
})

it('does not overwrite a post whose CID changed before the PDS write', async () => {
  mockCall.mockResolvedValueOnce({cid: 'updated-cid', value: post.record})
  expect(await runMutation()).toBeInstanceOf(PostChangedError)
  expect(mockCall).toHaveBeenCalledTimes(1)
  expect(mockCall.mock.calls[0][0]).toBe(com.atproto.repo.getRecord)
  expect(mockAppview.call).not.toHaveBeenCalled()
})

it('maps the actual SDK InvalidSwap failure to the original public error class', async () => {
  const error = new XrpcResponseError(
    getMain(com.atproto.repo.putRecord),
    new Response(JSON.stringify({error: 'InvalidSwap'}), {status: 400}),
    {encoding: 'application/json', body: {error: 'InvalidSwap'}},
  )
  mockCall.mockResolvedValueOnce({cid: post.cid, value: post.record})
  mockCall.mockRejectedValueOnce(error)
  expect(await runMutation()).toBeInstanceOf(PostChangedError)
  expect(mockCall).toHaveBeenCalledTimes(2)
  expect(mockCall.mock.calls[1][0]).toBe(com.atproto.repo.putRecord)
  expect(mockCall.mock.calls[1][1]).toMatchObject({swapRecord: post.cid})
  expect(mockAppview.call).not.toHaveBeenCalled()
})
