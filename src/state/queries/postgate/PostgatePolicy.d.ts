import {type app} from '#/lexicons'

export const POSTGATE_COLLECTION: 'app.bsky.feed.postgate'
export function createPostgateRecord(
  postgate: Omit<
    Partial<app.bsky.feed.postgate.Main>,
    'post' | 'detachedEmbeddingUris'
  > & {
    post: string
    detachedEmbeddingUris?: string[]
  },
): app.bsky.feed.postgate.Main
export function mergePostgateRecords(
  prev: app.bsky.feed.postgate.Main,
  next: Omit<Partial<app.bsky.feed.postgate.Main>, 'detachedEmbeddingUris'> & {
    detachedEmbeddingUris?: string[]
  },
): app.bsky.feed.postgate.Main
export const embeddingRules: {
  disableRule: {$type: 'app.bsky.feed.postgate#disableRule'}
}
