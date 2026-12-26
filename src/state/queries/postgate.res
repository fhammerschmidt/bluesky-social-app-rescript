type post = RescriptAtproto.PostView.t
type quoteUri = RescriptAtproto.AtUri.uriString
type embed = PostgateEmbeds.embed
type quoteInput = {post: post, quoteUri: quoteUri, action: [#detach | #reattach]}
@get external inputPost: quoteInput => post = "post"
@get external inputQuoteUri: quoteInput => quoteUri = "quoteUri"
@get external inputAction: quoteInput => string = "action"
@get external postEmbed: post => Nullable.t<embed> = "embed"
@obj external embedPatch: (~embed: unknown) => PostShadow.patch = ""

@get
external detachedUris: PostgatePolicy.record => Nullable.t<array<string>> = "detachedEmbeddingUris"

@module("#/env") external isWeb: bool = "IS_WEB"

let removeDetachedUri = (prev, post) => {
  let filtered = () => {
    switch detachedUris(prev) {
    | Nullable.Value(uris) =>
      let filtered = uris->JsArray.filter(uri => uri !== RescriptAtproto.PostView.uri(post))
      JsValue.isTruthy(filtered) ? filtered : []
    | _ => []
    }
  }
  if isWeb {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, prev)
    JsObject.defineProperty(
      copy,
      JsObject.String("detachedEmbeddingUris"),
      {value: JsValue.toUnknown(filtered()), enumerable: true, configurable: true, writable: true},
    )->ignore
    copy
  } else {
    JsObject.copyWithOverrides(prev, {"detachedEmbeddingUris": filtered()})
  }
}

type getPostsInput = {uris: array<quoteUri>}

@module("#/state/queries/post")
external useGetPosts: unit => getPostsInput => promise<array<post>> = "useGetPosts"

type logger
@module("#/logger") external logger: logger = "logger"
@send external logError: (logger, string, dict<unknown>) => unknown = "error"

let firstQuote = posts => {
  if isWeb {
    let first = ref(Nullable.undefined)
    for post of Array.asIterable(posts) {
      first := Nullable.make(post)
      break
    }
    first.contents
  } else {
    posts->JsArray.BabelHead.fromArray->JsArray.BabelHead.readNullable
  }
}

let useToggleQuoteDetachmentMutation =
  @directive("'use no memo'") () => {
    let pdsClient = ListQueryContext.usePdsClient()
    let queryClient = ReactQuery.useQueryClient()
    let getPosts = useGetPosts()
    let prevEmbed = React.useRef(Nullable.undefined)
    let mutationFn = React.useCallback2(async input => {
      let post = inputPost(input)
      let quoteUri = inputQuoteUri(input)
      let action = inputAction(input)
      prevEmbed.current = postEmbed(post)
      if action === "detach" {
        PostShadow.updatePostShadow(
          queryClient,
          RescriptAtproto.PostView.uri(post),
          embedPatch(
            ~embed=JsValue.toUnknown(
              PostgateEmbeds.createMaybeDetachedQuoteEmbed(
                Detached({
                  post,
                  quote: Nullable.undefined,
                  quoteUri: RescriptAtproto.AtUri.uriStringToString(quoteUri),
                }),
              ),
            ),
          ),
        )
      }
      let _ = await PostgateRecordApi.upsertPostgate(
        {pdsClient, postUri: RescriptAtproto.AtUri.uriStringToString(quoteUri)},
        async prev => {
          if JsValue.isTruthy(prev) {
            let prev = Nullable.getUnsafe(prev)
            switch action {
            | "detach" =>
              Nullable.make(
                PostgatePolicy.mergePostgateRecords(
                  prev,
                  {detachedEmbeddingUris: [RescriptAtproto.PostView.uri(post)]},
                ),
              )
            | "reattach" => Nullable.make(removeDetachedUri(prev, post))
            | _ => Nullable.undefined
            }
          } else if action === "detach" {
            Nullable.make(
              PostgatePolicy.createPostgateRecord({
                post: RescriptAtproto.AtUri.uriStringToString(quoteUri),
                detachedEmbeddingUris: [RescriptAtproto.PostView.uri(post)],
                embeddingRules: None,
              }),
            )
          } else {
            Nullable.undefined
          }
        },
      )
    }, (pdsClient, queryClient))
    let options = React.useMemo3(
      (): ReactQuery.asyncSuccessVariableErrorSettledOptions<quoteInput, unit> => {
        let onSuccess = NativeControl.createSelectedAwaitFinallyGuard(input => {
          let post = inputPost(input)
          let quoteUri = inputQuoteUri(input)
          let action = inputAction(input)
          if action !== "reattach" {
            None
          } else {
            Some({
              start: () => getPosts({uris: [quoteUri]}),
              onSuccess: posts => {
                let quote = firstQuote(posts)
                PostShadow.updatePostShadow(
                  queryClient,
                  RescriptAtproto.PostView.uri(post),
                  embedPatch(
                    ~embed=JsValue.toUnknown(
                      PostgateEmbeds.createMaybeDetachedQuoteEmbed(
                        Attached({
                          post,
                          quote: Nullable.getUnsafe(quote),
                          quoteUri: Nullable.undefined,
                        }),
                      ),
                    ),
                  ),
                )
              },
              onFailure: reason =>
                logError(
                  logger,
                  "Postgate: failed to get quote post for re-attachment",
                  dict{"safeMessage": JsPromise.rawMessage(reason)},
                )->ignore,
              onFinally: () => (),
            })
          }
        })
        {
          mutationFn,
          onSuccess: (_, input) => onSuccess(input),
          onError: (_, input) => {
            let post = inputPost(input)
            let action = inputAction(input)
            if action === "detach" && JsValue.isTruthy(prevEmbed.current) {
              if (
                LexiconBindings.isType(LexiconBindings.quoteEnvelope, prevEmbed.current) ||
                LexiconBindings.isType(LexiconBindings.quoteWithMedia, prevEmbed.current)
              ) {
                PostShadow.updatePostShadow(
                  queryClient,
                  RescriptAtproto.PostView.uri(post),
                  embedPatch(~embed=JsValue.toUnknown(prevEmbed.current)),
                )
              }
            }
          },
          onSettled: () => prevEmbed.current = Nullable.undefined,
        }
      },
      (getPosts, queryClient, mutationFn),
    )
    ReactQuery.useAsyncSuccessVariableErrorSettledMutation(options)
  }

let getPostgateRecord = PostgateRecordApi.getPostgateRecord
let writePostgateRecord = PostgateRecordApi.writePostgateRecord
let upsertPostgate = PostgateRecordApi.upsertPostgate
let createPostgateQueryKey = PostgateQueries.createPostgateQueryKey
let usePostgateQuery = PostgateQueries.usePostgateQuery
let useWritePostgateMutation = PostgateQueries.useWritePostgateMutation
let useToggleQuotepostEnabledMutation = PostgateQueries.useToggleQuotepostEnabledMutation
