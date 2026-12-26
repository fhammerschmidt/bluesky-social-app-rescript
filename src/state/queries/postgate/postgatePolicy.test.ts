import {
  createPostgateRecord,
  embeddingRules,
  mergePostgateRecords,
} from './PostgatePolicy'

it('merges detached URIs in first-seen order and retains the first rule object', () => {
  const post = 'at://did:plc:a/app.bsky.feed.post/anchor'
  const first = 'at://did:plc:a/app.bsky.feed.post/first'
  const second = 'at://did:plc:a/app.bsky.feed.post/second'
  const rule = {...embeddingRules.disableRule}
  const previous = createPostgateRecord({
    post,
    detachedEmbeddingUris: [first],
    embeddingRules: [rule],
  })
  const merged = mergePostgateRecords(previous, {
    detachedEmbeddingUris: [second, first],
    embeddingRules: [embeddingRules.disableRule],
  })
  expect(merged.post).toBe(post)
  expect(merged.detachedEmbeddingUris).toEqual([first, second])
  expect(merged.embeddingRules).toHaveLength(1)
  expect(merged.embeddingRules?.[0]).toBe(rule)
})
