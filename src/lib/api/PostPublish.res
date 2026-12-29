module Wire = RescriptAtproto.PostWire
module Client = RescriptAtproto.Client
module CommonWeb = RescriptAtproto.CommonWeb

type options = {
  thread: ComposerDraftTypes.thread,
  includeTopics: bool,
  replyTo?: string,
  onStateChange?: string => unit,
  langs?: array<string>,
  appviewClient: Client.t,
  chatClient: Client.t,
  pdsClient: Client.t,
}

type posted = {uris: array<string>}

type postParams = {uris: array<string>}
type postsResult = {posts: array<RescriptAtproto.PostView.t>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getPosts: Client.method<postParams, postsResult> = "getPosts"

type replyRecord = {reply: Nullable.t<Wire.reply>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: LexiconBindings.schema<replyRecord> = "post"

@module("./ReplyDeletedError") @instanceOf("ReplyDeletedError")
type replyDeletedError = private JsError.t

@module("./ReplyDeletedError") @new
external replyDeletedError: unit => replyDeletedError = "ReplyDeletedError"

let resolveReply = async (appviewClient, uri): option<Wire.reply> => {
  let data = await Client.call(appviewClient, getPosts, {uris: [uri]})
  let parentPost = data.posts->Array.getUnsafe(0)
  if !JsValue.isTruthy(parentPost) {
    JsExn.throw(replyDeletedError() :> JsError.t)
  }
  let parent: Wire.strongRef = {
    uri: RescriptAtproto.PostView.uri(parentPost),
    cid: RescriptAtproto.PostView.cid(parentPost),
  }
  let root = switch LexiconBindings.asType(
    postSchema,
    RescriptAtproto.PostView.record(parentPost),
  ) {
  | Nullable.Value(record) =>
    switch record.reply {
    | Nullable.Value(reply) if JsValue.isTruthy(reply) => reply.root
    | _ => parent
    }
  | _ => parent
  }
  Some({root, parent})
}

type applyWritesParams = {
  repo: string,
  writes: array<Wire.write<SdkRichText.facet, ThreadgatePolicy.record>>,
  validate: bool,
}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external applyWrites: Client.method<applyWritesParams, unknown> = "applyWrites"

type writeContext = {pdsClient: Client.t, params: applyWritesParams}
type safeMessageLog = {safeMessage: unknown}

let applyPostWrites = NativeControl.createPreparedAwaitRecovery(
  input => input,
  _ => None,
  (_, _) => (),
  (context: writeContext) => Client.call(context.pdsClient, applyWrites, context.params),
  (_, _) => (),
  (_, error) => {
    Logger.logger.error(
      LoggerTypes.Text("Failed to create post"),
      Some(({safeMessage: JsPromise.rawMessage(error)}: safeMessageLog)),
    )
    if NetworkError.isNetworkError(JsValue.toUnknown(error)) {
      JsError.throwWithMessage(
        Lingui.t`Post failed to upload. Please check your Internet connection and try again.`,
      )
    } else {
      JsExn.throw(error)
    }
  },
)

@get
external detachedEmbeddingUris: ComposerDraftTypes.postgate => Nullable.t<array<string>> =
  "detachedEmbeddingUris"

let hasEntries = values =>
  switch values {
  | Nullable.Value(values) => JsValue.isTruthy(values->Array.length)
  | _ => false
  }

let post = async (queryClient, opts: options): posted => {
  let thread = opts.thread
  opts.onStateChange->Option.forEach(callback => callback(Lingui.t`Processing...`))

  // Start the appview lookup before resolving each post's media/facets.
  let replyPromise = ref(
    switch opts.replyTo {
    | Some(uri) if uri !== "" => resolveReply(opts.appviewClient, uri)
    | _ => Promise.resolve(None)
    },
  )
  let langs = opts.langs->Option.map(langs => langs->Array.slice(~start=0, ~end=3))
  let did = Client.assertDid(opts.pdsClient)
  let writes = []
  let uris = []
  let now = Date.make()
  let tid = ref(None)
  let mediaContext: PostPublishMedia.context = {
    appviewClient: opts.appviewClient,
    chatClient: opts.chatClient,
    pdsClient: opts.pdsClient,
    queryClient,
    onStateChange: opts.onStateChange,
  }

  for i in 0 to thread.posts->Array.length - 1 {
    let draft = thread.posts->Array.getUnsafe(i)
    // Resolve both concurrently to avoid a waterfall.
    let richtextPromise = PostPublishMedia.resolveRT(opts.appviewClient, draft.richtext)
    let embedPromise = PostPublishMedia.resolveEmbed(mediaContext, draft)
    let labels = if draft.labels->Array.length > 0 {
      Some(
        (
          {
            Wire.tag: #"com.atproto.label.defs#selfLabels",
            values: draft.labels->Array.map(val => {Wire.val: val}),
          }: Wire.selfLabels
        ),
      )
    } else {
      None
    }

    // Distinct timestamps maintain thread order even for simultaneous writes.
    now->Date.setMilliseconds(Date.getMilliseconds(now) + 1)
    let nextTid = CommonWeb.nextTid(tid.contents)
    tid.contents = Some(nextTid)
    let rkey = CommonWeb.tidString(nextTid)
    let uri = `at://${did}/app.bsky.feed.post/${rkey}`
    uris->Array.push(uri)->ignore

    let richtext = await richtextPromise
    let embed = await embedPromise
    let reply = await replyPromise.contents
    let record: Wire.post<SdkRichText.facet> = {
      tag: #"app.bsky.feed.post",
      createdAt: RescriptAtproto.Syntax.toDatetimeString(now),
      text: SdkRichText.text(richtext),
      facets: SdkRichText.facetsRaw(richtext),
      topic: opts.includeTopics ? draft.topic : None,
      reply,
      embed,
      langs,
      labels,
    }
    writes
    ->Array.push(Wire.Post({tag: #"com.atproto.repo.applyWrites#create", rkey, value: record}))
    ->ignore

    if (
      i == 0 &&
        thread.threadgate->Array.some(setting =>
          switch setting {
          | ThreadgateTypes.Everybody(_) => false
          | _ => true
          }
        )
    ) {
      writes
      ->Array.push(
        Wire.Threadgate({
          tag: #"com.atproto.repo.applyWrites#create",
          rkey,
          value: ThreadgatePolicy.createThreadgateRecord({
            post: Some(uri),
            allow: ThreadgatePolicy.threadgateAllowUISettingToAllowRecordValue(thread.threadgate),
            hiddenReplies: None,
          }),
        }),
      )
      ->ignore
    }

    if (
      hasEntries(ComposerDraftTypes.postgateEmbeddingRules(thread.postgate)) ||
      hasEntries(detachedEmbeddingUris(thread.postgate))
    ) {
      let value = dict{
        ...thread.postgate,
        "$type": JsValue.toUnknown("app.bsky.feed.postgate"),
        "createdAt": JsValue.toUnknown(RescriptAtproto.Syntax.toDatetimeString(now)),
        "post": JsValue.toUnknown(uri),
      }
      writes
      ->Array.push(Wire.Postgate({tag: #"com.atproto.repo.applyWrites#create", rkey, value}))
      ->ignore
    }

    let cid = await ComputeCid.computeCid(record)
    let reference: Wire.strongRef = {cid, uri}
    let root =
      reply
      ->Option.flatMap(reply => Nullable.make(reply.root)->Nullable.toOption)
      ->Option.getOr(reference)
    replyPromise.contents = Promise.resolve(Some({Wire.root, parent: reference}))
  }

  await applyPostWrites({pdsClient: opts.pdsClient, params: {repo: did, writes, validate: true}})
  {uris: uris}
}
