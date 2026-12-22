type author = {did: string, handle: string}
type postView = {uri: RescriptAtproto.Identifiers.uriString, author: author}

type feedPost = {
  post: postView,
  reason: unknown,
  feedContext: option<string>,
  reqId: option<string>,
}

type postSource = {post: feedPost, feedSourceInfo?: unknown}
type via = {uri: string, cid: string}

type feedItem = {
  uri: RescriptAtproto.Identifiers.uriString,
  authorDid: string,
  feedContext: option<string>,
  reqId: option<string>,
  via: option<via>,
}

let stashPostSource: postSource => unit
let usePostSource: string => option<postSource>
let feedItemFromPostSource: postSource => feedItem
