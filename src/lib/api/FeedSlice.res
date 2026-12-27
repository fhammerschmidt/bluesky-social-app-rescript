module Types = FeedApiTypes
module Post = RescriptAtproto.PostView
module PostRecord = RescriptAtproto.PostRecord

type numbering = {opThreadPostIndex: float, opThreadPostCount: float}
type postRecord = PostRecord.t<unknown>

type item = {
  post: Post.t,
  record: postRecord,
  postNumbering: option<numbering>,
  parentAuthor: option<ProfileModeration.view>,
  isParentBlocked: bool,
  mutable isParentNotFound: bool,
}

type authors = {
  author: ProfileModeration.view,
  parentAuthor: option<ProfileModeration.view>,
  grandparentAuthor: option<ProfileModeration.view>,
  rootAuthor: option<ProfileModeration.view>,
}

type t = {
  @as("_reactKey") reactKey: string,
  @as("_feedPost") feedPost: Types.item,
  items: array<item>,
  isIncompleteThread: bool,
  isFallbackMarker: bool,
  isOrphan: bool,
  isThreadMuted: bool,
  rootUri: string,
  feedPostUri: string,
}

type position = Parent | Root
@get external numberingIndex: Types.item => option<float> = "opThreadPostIndex"
@get external numberingCount: Types.item => option<float> = "opThreadPostCount"
@get external authorProfile: Post.t => ProfileModeration.view = "author"
@get external sourceReason: Types.item => option<Types.reason> = "__source"
@get external feedContextValue: Types.item => option<string> = "feedContext"
@get external reqIdValue: Types.item => option<string> = "reqId"
@get external reasonIndexedAt: Types.reason => option<string> = "indexedAt"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: LexiconBindings.schema<postRecord> = "post"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external blockedPost: LexiconBindings.schema<Post.unavailable> = "blockedPost"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external notFoundPost: LexiconBindings.schema<Post.unavailable> = "notFoundPost"

let validNumbering = (index, count): option<numbering> =>
  switch (index, count) {
  | (Some(index), Some(count)) if !(index < 1.0 || count < 1.0 || index > count) =>
    Some({opThreadPostIndex: index, opThreadPostCount: count})
  | _ => None
  }

let getNumbering = value => validNumbering(numberingIndex(value), numberingCount(value))

let inferNumbering = (feedPost, position) => {
  let? Some(numbering) = getNumbering(feedPost)
  let index = switch position {
  | Root => 1.0
  | Parent => numbering.opThreadPostIndex - 1.0
  }
  validNumbering(Some(index), Some(numbering.opThreadPostCount))
}

let lookupNumbering = (byUri, post, feedPost, position) =>
  switch byUri->Map.get(Post.uri(post)) {
  | Some(value) => Some(value)
  | None => inferNumbering(feedPost, position)
  }

let asPost = value => LexiconBindings.asType(LexiconBindings.postView, value)->Nullable.toOption

let validRecord = post => {
  let value = Post.record(post)
  let? Some(record) = LexiconBindings.asType(postSchema, value)->Nullable.toOption
  LexiconBindings.matches(postSchema, value) ? Some(record) : None
}

let replyOf = (feedPost: Types.item) => feedPost.reply->Option.filter(JsValue.isTruthy)

let rootUri = (feedPost: Types.item) =>
  switch replyOf(feedPost)->Option.flatMap(reply => asPost(reply.root)) {
  | Some(root) => Post.uri(root)
  | None => Post.uri(feedPost.post)
  }

let indexedAt = (feedPost: Types.item) =>
  switch feedPost.reason {
  | Some(reason) if JsValue.isTruthy(reason) && JsObject.hasProperty(reason, "indexedAt") =>
    reasonIndexedAt(reason)->Option.getOr("undefined")
  | _ => Post.indexedAt(feedPost.post)
  }

let isThreadMuted = post =>
  post
  ->Post.viewer
  ->Nullable.toOption
  ->Option.flatMap(viewer => Post.threadMuted(viewer)->Nullable.toOption)
  ->Option.getOr(false)

let create = (feedPost: Types.item, numberingByUri): t => {
  let post = feedPost.post
  let isThreadMuted = isThreadMuted(post)
  let uri = Post.uri(post)
  let rootUri = rootUri(feedPost)
  let reactKey = `slice-${uri}-${indexedAt(feedPost)}`
  let fallback = uri === Post.uri(HomeFeedApi.\"FALLBACK_MARKER_POST".post)
  let items = []
  let orphan = ref(false)
  let incomplete = ref(false)

  // Hydrate the selected post first, then prepend valid parent/root context.
  // The construction state is local; only the item array remains mutable for
  // the existing per-post deduplication pass.
  let hydrate = (reply: Types.reply): option<unit> => {
    let? Some(parent) = asPost(reply.parent)
    let? Some(parentRecord) = validRecord(parent)
    let root = reply.root
    let rootIsView =
      LexiconBindings.isType(LexiconBindings.postView, root) ||
      LexiconBindings.isType(blockedPost, root) ||
      LexiconBindings.isType(notFoundPost, root)
    let grandparent = if (
      rootIsView &&
      PostRecord.reply(parentRecord)->Option.map(r => r.parent.uri) ===
        Some(FeedApiTypes.replyParentUri(root))
    ) {
      Some(root)
    } else {
      None
    }
    let grandparentBlocked = LexiconBindings.isType(blockedPost, grandparent)
    let grandparentNotFound = LexiconBindings.isType(notFoundPost, grandparent)
    items
    ->Array.unshift({
      post: parent,
      record: parentRecord,
      postNumbering: lookupNumbering(numberingByUri, parent, feedPost, Parent),
      parentAuthor: reply.grandparentAuthor,
      isParentBlocked: grandparentBlocked,
      isParentNotFound: grandparentNotFound,
    })
    ->ignore
    if grandparentBlocked {
      orphan := true
    }
    let? Some(root) = asPost(root)
    let? Some(rootRecord) = validRecord(root)
    if Post.uri(root) !== Post.uri(parent) {
      items
      ->Array.unshift({
        post: root,
        record: rootRecord,
        postNumbering: lookupNumbering(numberingByUri, root, feedPost, Root),
        parentAuthor: None,
        isParentBlocked: false,
        isParentNotFound: false,
      })
      ->ignore
      incomplete :=
        PostRecord.reply(parentRecord)->Option.map(r => r.parent.uri) !== Some(Post.uri(root))
    }
    Some()
  }
  let build = (): option<unit> => {
    let? Some(record) = validRecord(post)
    let parent = replyOf(feedPost)->Option.map(reply => reply.parent)
    let selected = {
      post,
      record,
      postNumbering: numberingByUri->Map.get(uri),
      parentAuthor: parent->Option.flatMap(asPost)->Option.map(authorProfile),
      isParentBlocked: LexiconBindings.isType(blockedPost, parent),
      isParentNotFound: LexiconBindings.isType(notFoundPost, parent),
    }
    items->Array.push(selected)->ignore
    switch replyOf(feedPost) {
    | None =>
      if JsValue.isTruthy(PostRecord.reply(record)) {
        orphan := true
        selected.isParentNotFound = true
      }
    | Some(_) if JsValue.isTruthy(feedPost.reason) => ()
    | Some(reply) =>
      if hydrate(reply) === None {
        orphan := true
      }
    }
    Some()
  }
  if !fallback {
    build()->ignore
  }
  {
    reactKey,
    feedPost,
    items,
    isIncompleteThread: incomplete.contents,
    isFallbackMarker: fallback,
    isOrphan: orphan.contents,
    isThreadMuted,
    rootUri,
    feedPostUri: uri,
  }
}

let createSlices = feed => {
  let numberingByUri = Map.make()
  for item of Array.asIterable(feed) {
    switch getNumbering(item) {
    | Some(numbering) => numberingByUri->Map.set(Post.uri(item.Types.post), numbering)
    | None => ()
    }
  }
  feed
  ->Array.map(item => create(item, numberingByUri))
  ->Array.filter(slice => slice.items->Array.length > 0 || slice.isFallbackMarker)
}

let isQuotePost = slice => {
  let embed = Post.embed(slice.feedPost.post)
  LexiconBindings.isType(LexiconBindings.quoteEnvelope, embed) ||
  LexiconBindings.isType(LexiconBindings.quoteWithMedia, embed)
}

let isReply = slice =>
  switch LexiconBindings.asType(postSchema, Post.record(slice.feedPost.post))->Nullable.toOption {
  | Some(record) => JsValue.isTruthy(PostRecord.reply(record))
  | None => false
  }

let reason = slice =>
  JsObject.hasProperty(slice.feedPost, "__source")
    ? sourceReason(slice.feedPost)
    : slice.feedPost.reason

let feedContext = slice => feedContextValue(slice.feedPost)
let reqId = slice => reqIdValue(slice.feedPost)
let isRepost = slice => LexiconBindings.isType(Types.reasonRepost, slice.feedPost.reason)
let likeCount = slice => Post.likeCount(slice.feedPost.post)->Nullable.toOption->Option.getOr(0.0)
let containsUri = (slice, uri) => slice.items->Array.some(item => Post.uri(item.post) === uri)

let getAuthors = slice => {
  let feedPost = slice.feedPost
  {
    author: authorProfile(feedPost.post),
    parentAuthor: replyOf(feedPost)
    ->Option.flatMap(reply => asPost(reply.parent))
    ->Option.map(authorProfile),
    grandparentAuthor: replyOf(feedPost)->Option.flatMap(reply => reply.grandparentAuthor),
    rootAuthor: replyOf(feedPost)
    ->Option.flatMap(reply => asPost(reply.root))
    ->Option.map(authorProfile),
  }
}
