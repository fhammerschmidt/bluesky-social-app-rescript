import {type app} from '#/lexicons'
import {
  createEmbedViewDetachedRecord,
  createMaybeDetachedQuoteEmbed,
  getMaybeDetachedQuoteEmbed,
} from './PostgateEmbeds'

it('reattaches a real detached quote while forwarding its post record and author', () => {
  const quote: app.bsky.feed.defs.PostView = {
    uri: 'at://did:plc:a/app.bsky.feed.post/quote',
    cid: 'bafypost',
    author: {did: 'did:plc:a', handle: 'alice.test'},
    record: {text: 'quote'},
    indexedAt: '2024-01-01T00:00:00Z',
  }
  const embed = createEmbedViewDetachedRecord({uri: quote.uri})
  const post: app.bsky.feed.defs.PostView = {
    ...quote,
    uri: 'at://did:plc:a/app.bsky.feed.post/anchor',
    embed,
  }
  expect(getMaybeDetachedQuoteEmbed({post, viewerDid: 'did:plc:a'})).toEqual({
    embed,
    uri: quote.uri,
    isOwnedByViewer: true,
    isDetached: true,
  })
  const attached = createMaybeDetachedQuoteEmbed({
    post,
    quote,
    quoteUri: undefined,
    detached: false,
  })
  expect(attached).toMatchObject({
    $type: 'app.bsky.embed.record#view',
    record: {$type: 'app.bsky.embed.record#viewRecord', uri: quote.uri},
  })
  expect(attached?.record).toHaveProperty('value', quote.record)
  expect(attached?.record).toHaveProperty('author', quote.author)
})
