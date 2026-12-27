// A sentinel used only for the existing 'fallback to Discover' row. It is not
// an actual SDK post view, and its deliberately synthetic URI is the marker.
external asFeedItem: {
  post: {
    uri: string,
    cid: string,
    record: dict<unknown>,
    author: {did: string, handle: string},
    indexedAt: string,
  },
} => FeedApiTypes.item = "%identity"

let make = () =>
  asFeedItem({
    post: {
      uri: "fallback-marker-post",
      cid: "fake",
      record: dict{},
      author: {did: "did:fake", handle: "fake.com"},
      indexedAt: Date.make()->Date.toISOString,
    },
  })
