type record = ThreadgatePolicy.record
type client = RescriptAtproto.Client.t
module AtUri = RescriptAtproto.AtUri

type request = {pdsClient: client, postUri: string}
@get external requestClient: request => client = "pdsClient"
@get external requestUri: request => string = "postUri"

type prepared = {client: client, uri: AtUri.t}
type resolveParams = {handle: string}
type resolvedHandle = {did: string}

@module("#/lexicons") @scope(("com", "atproto", "identity"))
external resolveHandle: RescriptAtproto.Client.method<resolveParams, resolvedHandle> =
  "resolveHandle"

type readParams = {repo: string, collection: string, rkey: string}
type readResponse = {value: unknown}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external getRecord: RescriptAtproto.Client.method<readParams, readResponse> = "getRecord"

@get external responseValue: readResponse => unknown = "value"
@get external checkedResponseValue: readResponse => record = "value"

@module("#/lib/async/retry")
external retry: (int, JsPromise.reason => bool, unit => promise<'a>) => promise<'a> = "retry"

@module("#/lib/async/retry")
external networkRetry: (int, unit => promise<'a>) => promise<'a> = "networkRetry"

@module("#/lib/xrpcErrorPolicy")
external isRecordNotFoundError: JsPromise.reason => bool = "isRecordNotFoundError"

let getThreadgateRecord = NativeControl.createPreparedAwaitRecovery(
  request => {
    let client = requestClient(request)
    let postUri = requestUri(request)
    {client, uri: AtUri.make(postUri)}
  },
  context =>
    if AtUri.host(context.uri)->String.startsWith("did:") {
      None
    } else {
      Some(
        () =>
          RescriptAtproto.Client.call(
            context.client,
            resolveHandle,
            {
              handle: AtUri.host(context.uri),
            },
          ),
      )
    },
  (context, resolved) => AtUri.setHost(context.uri, resolved.did),
  context =>
    retry(
      2,
      error => !isRecordNotFoundError(error),
      () =>
        RescriptAtproto.Client.call(
          context.client,
          getRecord,
          {
            repo: AtUri.host(context.uri),
            collection: "app.bsky.feed.threadgate",
            rkey: AtUri.rkeySafe(context.uri),
          },
        ),
    ),
  (_, data) =>
    if (
      JsValue.isTruthy(responseValue(data)) &&
      LexiconBindings.matches(PostPresentationUi.threadgateSchema, responseValue(data))
    ) {
      Null.Value(checkedResponseValue(data))
    } else {
      Null.null
    },
  (_, reason) => isRecordNotFoundError(reason) ? Null.null : JsExn.throw(reason),
)

type writeRequest = {pdsClient: client, postUri: string, threadgate: record}
@get external writeClient: writeRequest => client = "pdsClient"
@get external writeUri: writeRequest => string = "postUri"
@get external writeRecord: writeRequest => record = "threadgate"

type writeParams = {repo: string, collection: string, rkey: string, record: record}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external putRecord: RescriptAtproto.Client.method<writeParams, unknown> = "putRecord"

let writeThreadgateRecord = async options => {
  let client = writeClient(options)
  let postUri = writeUri(options)
  let threadgate = writeRecord(options)
  let postUrip = AtUri.make(postUri)
  let record = ThreadgatePolicy.createThreadgateRecord({
    post: Some(postUri),
    allow: ThreadgatePolicy.recordAllow(threadgate),
    hiddenReplies: Some({
      let hidden = ThreadgatePolicy.recordHiddenReplies(threadgate)
      JsValue.isTruthy(hidden) ? Option.getUnsafe(hidden) : []
    }),
  })
  let _ = await networkRetry(2, () =>
    RescriptAtproto.Client.call(
      client,
      putRecord,
      {
        repo: RescriptAtproto.Client.assertDid(client),
        collection: "app.bsky.feed.threadgate",
        rkey: AtUri.rkeySafe(postUrip),
        record,
      },
    )
  )
}

let \"MAX_HIDDEN_REPLIES" = 300.0

@module("./ThreadgateErrors") @new
external maxHiddenRepliesError: unit => JsError.t = "MaxHiddenRepliesError"

@module("./ThreadgateErrors") @new
external invalidInteractionSettingsError: unit => JsError.t = "InvalidInteractionSettingsError"

let validateThreadgateRecordOrThrow = record =>
  switch LexiconBindings.safeParse(PostPresentationUi.threadgateSchema, record) {
  | RescriptAtproto.LexiconSchema.Valid({value}) =>
    let hidden = ThreadgatePolicy.recordHiddenReplies(value)
    switch Nullable.fromOption(hidden) {
    | Nullable.Value(hidden) if JsArray.rawLength(hidden) > \"MAX_HIDDEN_REPLIES" =>
      JsExn.throw(maxHiddenRepliesError())
    | _ => ()
    }
  | Invalid(_) => JsExn.throw(invalidInteractionSettingsError())
  }

let upsertThreadgate = async (options, callback) => {
  let client = requestClient(options)
  let postUri = requestUri(options)
  let previous = await getThreadgateRecord({pdsClient: client, postUri})
  let next = await callback(previous)
  if JsValue.isTruthy(next) {
    let record = Nullable.getUnsafe(next)
    validateThreadgateRecordOrThrow(record)
    await writeThreadgateRecord({pdsClient: client, postUri, threadgate: record})
  }
}

@module("#/env") external isWeb: bool = "IS_WEB"
type allowPatch = {allow: option<ThreadgateTypes.rules>}
external copiedRecord: dict<unknown> => record = "%identity"

let withAllow = (prev, allow) =>
  if isWeb {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, prev)
    JsObject.defineProperty(
      copy,
      JsObject.String("allow"),
      {
        value: JsValue.toUnknown(
          ThreadgatePolicy.threadgateAllowUISettingToAllowRecordValue(allow),
        ),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )->ignore
    copiedRecord(copy)
  } else {
    JsObject.copyWithOverrides(
      prev,
      {allow: ThreadgatePolicy.threadgateAllowUISettingToAllowRecordValue(allow)},
    )
  }

type updateRequest = {pdsClient: client, postUri: string, allow: array<ThreadgateTypes.setting>}
@get external updateClient: updateRequest => client = "pdsClient"
@get external updateUri: updateRequest => string = "postUri"
@get external updateAllow: updateRequest => array<ThreadgateTypes.setting> = "allow"

let updateAllowFor = (pdsClient, postUri, allow) =>
  upsertThreadgate({pdsClient, postUri}, async prev =>
    Nullable.make(
      JsValue.isTruthy(prev)
        ? withAllow(Null.getUnsafe(prev), allow)
        : ThreadgatePolicy.createThreadgateRecord({
            post: Some(postUri),
            allow: ThreadgatePolicy.threadgateAllowUISettingToAllowRecordValue(allow),
            hiddenReplies: None,
          }),
    )
  )

let updateThreadgateAllow = JsPromise.assimilatedAsync(async options => {
  let client = updateClient(options)
  let postUri = updateUri(options)
  let allow = updateAllow(options)
  updateAllowFor(client, postUri, allow)
})

type hiddenPatch = {hiddenReplies: array<string>}

let filteredHidden = (prev, replyUri) =>
  switch Nullable.fromOption(ThreadgatePolicy.recordHiddenReplies(prev)) {
  | Nullable.Value(hidden) =>
    let filtered = JsArray.filter(hidden, uri => uri !== replyUri)
    JsValue.isTruthy(filtered) ? filtered : []
  | _ => []
  }

let withHiddenReplyRemoved = (prev, replyUri) =>
  if isWeb {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, prev)
    JsObject.defineProperty(
      copy,
      JsObject.String("hiddenReplies"),
      {
        value: JsValue.toUnknown(filteredHidden(prev, replyUri)),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )->ignore
    copiedRecord(copy)
  } else {
    JsObject.copyWithOverrides(prev, {hiddenReplies: filteredHidden(prev, replyUri)})
  }
