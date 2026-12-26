module AtUri = RescriptAtproto.AtUri
module PostView = RescriptAtproto.PostView

type embed = LexiconBindings.viewEmbed
type post = PostView.t
type rawQuoteRecord

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external detachedSchema: LexiconBindings.schema<rawQuoteRecord> = "viewDetached"

type rawLabel
@get external postEmbed: post => embed = "embed"
@get external embedRecord: embed => rawQuoteRecord = "record"
@get external nestedRecord: rawQuoteRecord => rawQuoteRecord = "record"
@get external recordUri: rawQuoteRecord => string = "uri"
@get external postLabels: post => Nullable.t<array<rawLabel>> = "labels"

type detachedInput = {uri: string}
@get external detachedUri: detachedInput => string = "uri"

type detachedRecord = {
  @as("$type") kind: [#"app.bsky.embed.record#viewDetached"],
  uri: string,
  detached: bool,
}

@obj external makeDetachedEnvelope: (~$type: string, ~record: detachedRecord) => embed = ""

let createEmbedViewDetachedRecord = input => {
  let uri = detachedUri(input)
  makeDetachedEnvelope(
    ~$type="app.bsky.embed.record#view",
    ~record={kind: #"app.bsky.embed.record#viewDetached", uri, detached: true},
  )
}

@obj
external viewRecord: (
  ~$type: string,
  ~uri: string,
  ~cid: string,
  ~author: PostView.author,
  ~value: unknown,
  ~labels: Nullable.t<array<rawLabel>>,
  ~replyCount: Nullable.t<float>,
  ~repostCount: Nullable.t<float>,
  ~likeCount: Nullable.t<float>,
  ~quoteCount: Nullable.t<float>,
  ~indexedAt: string,
  ~embeds: array<embed>,
) => Post.postRecord = ""

let createEmbedViewRecordFromPost = post =>
  viewRecord(
    ~$type="app.bsky.embed.record#viewRecord",
    ~uri=PostView.uri(post),
    ~cid=PostView.cid(post),
    ~author=PostView.author(post),
    ~value=PostView.record(post),
    ~labels=postLabels(post),
    ~replyCount=PostView.replyCount(post),
    ~repostCount=PostView.repostCount(post),
    ~likeCount=PostView.likeCount(post),
    ~quoteCount=PostView.quoteCount(post),
    ~indexedAt=PostView.indexedAt(post),
    ~embeds=JsValue.isTruthy(postEmbed(post)) ? [postEmbed(post)] : [],
  )

type recordInput = {post: post}
@get external recordPost: recordInput => post = "post"
@obj external makeRecordEnvelope: (~$type: string, ~record: Post.postRecord) => embed = ""

let createEmbedRecordView = input => {
  let post = recordPost(input)
  makeRecordEnvelope(
    ~$type="app.bsky.embed.record#view",
    ~record=createEmbedViewRecordFromPost(post),
  )
}

@module("#/env") external isWeb: bool = "IS_WEB"
// The production native transform uses Object.assign; web copies own data
// properties before evaluating overrides. Preserve getter ordering on both.
external copiedEmbed: dict<unknown> => embed = "%identity"

let copyWithRecord = (source, makeRecord) => {
  if isWeb {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, source)
    JsObject.defineProperty(
      copy,
      JsObject.String("record"),
      {
        value: JsValue.toUnknown(makeRecord()),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )->ignore
    copiedEmbed(copy)
  } else {
    JsObject.assignTwo(dict{}, source, {"record": makeRecord()})->copiedEmbed
  }
}

type withMediaInput = {post: post, quote: post}
@get external mediaPost: withMediaInput => post = "post"
@get external mediaQuote: withMediaInput => post = "quote"

let createEmbedRecordWithMediaView = input => {
  let post = mediaPost(input)
  let quote = mediaQuote(input)
  if !LexiconBindings.isType(LexiconBindings.quoteWithMedia, postEmbed(post)) {
    Nullable.undefined
  } else {
    // JS's `source || {}` only differs from the direct copy for falsey values;
    // these are intentionally treated as an empty source here.
    let source = postEmbed(post)
    let source = JsValue.isTruthy(source) ? JsValue.toUnknown(source) : JsValue.toUnknown(dict{})
    Nullable.make(copyWithRecord(source, () => {"record": createEmbedViewRecordFromPost(quote)}))
  }
}

@tag("detached")
type maybeInput =
  | @as(false) Attached({post: post, quote: post, quoteUri: Nullable.t<string>})
  | @as(true) Detached({post: post, quote: Nullable.t<post>, quoteUri: string})

@get external maybePost: maybeInput => post = "post"
@get external maybeQuote: maybeInput => post = "quote"
@get external maybeQuoteUri: maybeInput => string = "quoteUri"
@get external maybeDetached: maybeInput => bool = "detached"

let createMaybeDetachedQuoteEmbed = input => {
  let post = maybePost(input)
  let quote = maybeQuote(input)
  let quoteUri = maybeQuoteUri(input)
  let detached = maybeDetached(input)
  if LexiconBindings.isType(LexiconBindings.quoteEnvelope, postEmbed(post)) {
    Nullable.make(
      detached
        ? createEmbedViewDetachedRecord({uri: quoteUri})
        : createEmbedRecordView({post: quote}),
    )
  } else if LexiconBindings.isType(LexiconBindings.quoteWithMedia, postEmbed(post)) {
    if detached {
      Nullable.make(
        copyWithRecord(JsValue.toUnknown(postEmbed(post)), () =>
          createEmbedViewDetachedRecord({uri: quoteUri})
        ),
      )
    } else {
      createEmbedRecordWithMediaView({post, quote})
    }
  } else {
    Nullable.undefined
  }
}

type infoInput = {viewerDid: string, post: post}
@get external infoViewerDid: infoInput => string = "viewerDid"
@get external infoPost: infoInput => post = "post"
type quoteEmbed = {embed: embed, uri: AtUri.uriString, isOwnedByViewer: bool, isDetached: bool}

let makeInfo = (post, viewerDid, urip, isDetached) =>
  Nullable.make({
    embed: postEmbed(post),
    uri: AtUri.toString(urip),
    isOwnedByViewer: AtUri.host(urip) === viewerDid,
    isDetached,
  })

let getMaybeDetachedQuoteEmbed = input => {
  let viewerDid = infoViewerDid(input)
  let post = infoPost(input)
  if LexiconBindings.isType(LexiconBindings.quoteEnvelope, postEmbed(post)) {
    if LexiconBindings.isType(detachedSchema, embedRecord(postEmbed(post))) {
      makeInfo(post, viewerDid, AtUri.make(recordUri(embedRecord(postEmbed(post)))), true)
    } else if LexiconBindings.isType(LexiconBindings.quotedRecord, embedRecord(postEmbed(post))) {
      makeInfo(post, viewerDid, AtUri.make(recordUri(embedRecord(postEmbed(post)))), false)
    } else {
      Nullable.undefined
    }
  } else if LexiconBindings.isType(LexiconBindings.quoteWithMedia, postEmbed(post)) {
    if LexiconBindings.isType(detachedSchema, nestedRecord(embedRecord(postEmbed(post)))) {
      makeInfo(
        post,
        viewerDid,
        AtUri.make(recordUri(nestedRecord(embedRecord(postEmbed(post))))),
        true,
      )
    } else if (
      LexiconBindings.isType(
        LexiconBindings.quotedRecord,
        nestedRecord(embedRecord(postEmbed(post))),
      )
    ) {
      makeInfo(
        post,
        viewerDid,
        AtUri.make(recordUri(nestedRecord(embedRecord(postEmbed(post))))),
        false,
      )
    } else {
      Nullable.undefined
    }
  } else {
    Nullable.undefined
  }
}
