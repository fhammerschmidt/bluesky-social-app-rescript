module Post = RescriptAtproto.PostView
module AtUri = RescriptAtproto.AtUri

type recordView = {uri: string, author: {handle: string}}
external postRecordView: Post.t => recordView = "%identity"
external quotedRecordView: LexiconBindings.quotedRecord => recordView = "%identity"

let didOrHandleUriMatches = (atUri, record: recordView) =>
  if AtUri.host(atUri)->String.startsWith("did:") {
    AtUri.href(atUri) === record.uri
  } else {
    AtUri.host(atUri) === record.author.handle && record.uri->String.endsWith(AtUri.rkey(atUri))
  }

let matchesPost = (uri, post) => didOrHandleUriMatches(uri, postRecordView(post))
let matchesQuote = (uri, quote) => didOrHandleUriMatches(uri, quotedRecordView(quote))

let getEmbeddedPost = value => {
  let check = value => {
    let? Some(quote) =
      LexiconBindings.asType(LexiconBindings.quotedRecord, value)->Nullable.toOption
    LexiconBindings.isType(LexiconBindings.feedPostRecord, LexiconBindings.quoteValue(quote))
      ? Some(quote)
      : None
  }
  switch LexiconBindings.asType(LexiconBindings.quoteEnvelope, value)
  ->Nullable.toOption
  ->Option.flatMap(record => check(record.record)) {
  | Some(quote) => Some(quote)
  | None =>
    LexiconBindings.asType(LexiconBindings.quoteWithMedia, value)
    ->Nullable.toOption
    ->Option.flatMap(record => check(record.record.record))
  }
}

type quotePost = {
  uri: string,
  cid: string,
  author: ProfileModeration.view,
  record: unknown,
  indexedAt: string,
  labels: option<array<unknown>>,
  embed: option<unknown>,
  likeCount: option<float>,
  quoteCount: option<float>,
  replyCount: option<float>,
  repostCount: option<float>,
}

external asPost: quotePost => Post.t = "%identity"
@get external quoteUri: LexiconBindings.quotedRecord => string = "uri"
@get external quoteCid: LexiconBindings.quotedRecord => string = "cid"
@get external quoteIndexedAt: LexiconBindings.quotedRecord => string = "indexedAt"
@get external quoteLabels: LexiconBindings.quotedRecord => option<array<unknown>> = "labels"
@get external quoteLikeCount: LexiconBindings.quotedRecord => option<float> = "likeCount"
@get external quoteQuoteCount: LexiconBindings.quotedRecord => option<float> = "quoteCount"
@get external quoteReplyCount: LexiconBindings.quotedRecord => option<float> = "replyCount"
@get external quoteRepostCount: LexiconBindings.quotedRecord => option<float> = "repostCount"

let embedViewRecordToPostView = quote =>
  asPost({
    uri: quoteUri(quote),
    cid: quoteCid(quote),
    author: LexiconBindings.quotedAuthor(quote),
    record: LexiconBindings.quoteValue(quote),
    indexedAt: quoteIndexedAt(quote),
    labels: quoteLabels(quote),
    embed: LexiconBindings.quoteEmbeds(quote)->Option.flatMap(embeds => embeds->Array.get(0)),
    likeCount: quoteLikeCount(quote),
    quoteCount: quoteQuoteCount(quote),
    replyCount: quoteReplyCount(quote),
    repostCount: quoteRepostCount(quote),
  })
