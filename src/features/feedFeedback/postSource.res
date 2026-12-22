module AtUri = RescriptAtproto.AtUri
module Ids = RescriptAtproto.Identifiers

type author = {did: string, handle: string}
type postView = {uri: Ids.uriString, author: author}

type feedPost = {
  post: postView,
  reason: unknown,
  feedContext: option<string>,
  reqId: option<string>,
}

type postSource = {post: feedPost, feedSourceInfo?: unknown}
type via = {uri: string, cid: string}

type feedItem = {
  uri: Ids.uriString,
  authorDid: string,
  feedContext: option<string>,
  reqId: option<string>,
  via: option<via>,
}

@module("#/features/feedFeedback") external repostVia: unknown => option<via> = "repostVia"

type logger
type logData = {uri: Ids.uriString}
@module("#/logger") @scope(("Logger", "Context")) external logContext: string = "PostSource"
@module("#/logger") @scope("Logger") external createLogger: string => logger = "create"
@send external debug: (logger, string, logData) => unit = "debug"
let logger = createLogger(logContext)

// A source belongs only to the navigation immediately following the feed tap.
let sourceTtlMs = 10000.0
type entry = {source: postSource, stashedAt: float}
let sources: Map.t<string, entry> = Map.make()

// Handles are case-insensitive, so normalize the route authority only.
let normalize = uri =>
  try {
    let urip = AtUri.make(uri)
    urip->AtUri.setHost(urip->AtUri.host->String.toLowerCase)
    Some(urip->AtUri.toString->AtUri.uriStringToString)
  } catch {
  | _ => None
  }

let keysFor = (source: postSource) => {
  let feedPost = source.post
  let keys = Set.make()
  let byDid = normalize(feedPost.post.uri->Ids.uriToString)
  byDid->Option.forEach(key => {
    if Bindings.JsValue.isTruthy(key) {
      keys->Set.add(key)
    }
  })
  let urip = AtUri.make(feedPost.post.uri->Ids.uriToString)
  urip->AtUri.setHost(feedPost.post.author.handle)
  let byHandle = normalize(urip->AtUri.toString->AtUri.uriStringToString)
  byHandle->Option.forEach(key => {
    if Bindings.JsValue.isTruthy(key) {
      keys->Set.add(key)
    }
  })
  keys->Set.asIterable->Array.fromIterable
}

let pruneExpired = () => {
  let now = Date.now()
  for pair of sources->Map.asIterable {
    let (key, entry) = pair
    if now -. entry.stashedAt > sourceTtlMs {
      sources->Map.delete(key)->ignore
    }
  }
}

let stashPostSource = (source: postSource) => {
  pruneExpired()
  let entry = {source, stashedAt: Date.now()}
  for key of keysFor(source)->Array.asIterable {
    sources->Map.set(key, entry)
  }
  logger->debug("stash", {uri: source.post.post.uri})
}

let peek = uri =>
  switch normalize(uri) {
  | Some(key) if Bindings.JsValue.isTruthy(key) =>
    switch sources->Map.get(key) {
    | Some(entry) if !(Date.now() -. entry.stashedAt > sourceTtlMs) => Some(entry.source)
    | _ => None
    }
  | _ => None
  }

// Keep the initial source for the screen's lifetime. Take it after mount, but
// never remove a newer feed tap for the same post.
let usePostSource = uri => {
  let (source, _) = React.useState(() => peek(uri))
  React.useEffect(() => {
    switch source {
    | Some(source) =>
      for key of keysFor(source)->Array.asIterable {
        switch sources->Map.get(key) {
        | Some(entry) if entry.source === source => sources->Map.delete(key)->ignore
        | _ => ()
        }
      }
      logger->debug("take", {uri: source.post.post.uri})
    | None => ()
    }
    None
  }, [source])
  source
}

let feedItemFromPostSource = (source: postSource): feedItem => {
  let feedPost = source.post
  {
    uri: feedPost.post.uri,
    authorDid: feedPost.post.author.did,
    feedContext: feedPost.feedContext,
    reqId: feedPost.reqId,
    via: repostVia(feedPost.reason),
  }
}
