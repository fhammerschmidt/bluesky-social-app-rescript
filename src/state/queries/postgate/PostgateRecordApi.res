type record = PostgatePolicy.record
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

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postgateSchema: LexiconBindings.schema<record> = "postgate"

@module("#/lib/async/retry")
external retry: (int, JsPromise.reason => bool, unit => promise<'a>) => promise<'a> = "retry"

@module("#/lib/async/retry")
external networkRetry: (int, unit => promise<'a>) => promise<'a> = "networkRetry"

@module("#/lib/xrpcErrorPolicy")
external isRecordNotFoundError: JsPromise.reason => bool = "isRecordNotFoundError"

let getPostgateRecord = NativeControl.createPreparedAwaitRecovery(
  request => {
    let client = requestClient(request)
    let postUri = requestUri(request)
    {client, uri: AtUri.make(postUri)}
  },
  context =>
    AtUri.host(context.uri)->String.startsWith("did:")
      ? None
      : Some(
          () =>
            RescriptAtproto.Client.call(
              context.client,
              resolveHandle,
              {handle: AtUri.host(context.uri)},
            ),
        ),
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
            collection: PostgatePolicy.\"POSTGATE_COLLECTION",
            rkey: AtUri.rkeySafe(context.uri),
          },
        ),
    ),
  (_, data) =>
    if (
      JsValue.isTruthy(responseValue(data)) &&
      LexiconBindings.matches(postgateSchema, responseValue(data))
    ) {
      Nullable.make(checkedResponseValue(data))
    } else {
      Nullable.undefined
    },
  (_, reason) => isRecordNotFoundError(reason) ? Nullable.undefined : JsExn.throw(reason),
)

type writeRequest = {pdsClient: client, postUri: string, postgate: record}
@get external writeClient: writeRequest => client = "pdsClient"
@get external writeUri: writeRequest => string = "postUri"
@get external writeRecord: writeRequest => record = "postgate"
type writeParams = {repo: string, collection: string, rkey: string, record: record}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external putRecord: RescriptAtproto.Client.method<writeParams, unknown> = "putRecord"

let writePostgateRecord = async input => {
  let client = writeClient(input)
  let postUri = writeUri(input)
  let postgate = writeRecord(input)
  let uri = AtUri.make(postUri)
  let _ = await networkRetry(2, () =>
    RescriptAtproto.Client.call(
      client,
      putRecord,
      {
        repo: RescriptAtproto.Client.assertDid(client),
        collection: PostgatePolicy.\"POSTGATE_COLLECTION",
        rkey: AtUri.rkeySafe(uri),
        record: postgate,
      },
    )
  )
}

let upsertPostgate = async (input, callback) => {
  let client = requestClient(input)
  let postUri = requestUri(input)
  let previous = await getPostgateRecord({pdsClient: client, postUri})
  let next = await callback(previous)
  if JsValue.isTruthy(next) {
    await writePostgateRecord({pdsClient: client, postUri, postgate: Nullable.getUnsafe(next)})
  }
}
