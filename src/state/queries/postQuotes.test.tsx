import {type PropsWithChildren} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {app} from '#/lexicons'
import {usePostQuotesQuery} from './PostQuotesQuery'
import {findAllPostsInQueryData} from './QuoteQueryCache'

const mockCall = jest.fn()
jest.mock('#/state/session', () => ({
  useAppviewClient: () => ({call: mockCall}),
}))

test('deduplicates across raw quote pages before removing detached quotes', async () => {
  const client = new QueryClient({
    defaultOptions: {queries: {retry: false, structuralSharing: false}},
  })
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  const uri = 'at://did:plc:example/app.bsky.feed.post/3n5o7nculls2x'
  const first = {uri: uri + 'a', author: {did: 'did:plc:example'}}
  const detached = {
    uri: uri + 'b',
    author: first.author,
    embed: {
      $type: 'app.bsky.embed.record#view',
      record: {$type: 'app.bsky.embed.record#viewDetached'},
    },
  }
  const duplicate = {uri: detached.uri, author: first.author}
  const next = {uri: uri + 'c', author: first.author}
  const firstPage = {posts: [first, detached], cursor: 'next'}
  const nextPage = {posts: [duplicate, next]}
  mockCall.mockResolvedValueOnce(firstPage).mockResolvedValueOnce(nextPage)
  const hook = renderHook(() => usePostQuotesQuery(uri, {quoteSort: 'top'}), {
    wrapper,
  })
  await waitFor(() =>
    expect(hook.result.current.data?.pages[0].posts).toEqual([first]),
  )
  await act(async () => {
    await hook.result.current.fetchNextPage()
  })
  await waitFor(() =>
    expect(hook.result.current.data?.pages[1].posts).toEqual([next]),
  )
  expect(mockCall.mock.calls).toEqual([
    [app.bsky.feed.getQuotes, {uri, limit: 30, cursor: undefined, sort: 'top'}],
    [app.bsky.feed.getQuotes, {uri, limit: 30, cursor: 'next', sort: 'top'}],
  ])
  const raw = client.getQueryData<{pages: unknown[]}>([
    'post-quotes',
    uri,
    'top',
  ])!
  expect(raw.pages[0]).toBe(firstPage)
  expect(raw.pages[1]).toBe(nextPage)
  const matches = [...findAllPostsInQueryData(client, detached.uri)]
  expect(matches[0]).toBe(detached)
  expect(matches[1]).toBe(duplicate)
  hook.unmount()
  client.clear()
})
