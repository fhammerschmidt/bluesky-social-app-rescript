module Client = RescriptAtproto.Client
module PostView = RescriptAtproto.PostView
module PostRecord = EditPostUtil

type errorClass
@module("./EditPostErrors") @new external postChangedError: unit => JsError.t = "PostChangedError"

@module("./EditPostErrors") @new
external editNotConfirmedError: unit => JsError.t = "EditNotConfirmedError"

@module("./EditPostErrors") external postChangedErrorClass: errorClass = "PostChangedError"

@module("./EditPostErrors")
external editNotConfirmedErrorClass: errorClass = "EditNotConfirmedError"

let \"PostChangedError" = postChangedErrorClass
let \"EditNotConfirmedError" = editNotConfirmedErrorClass

type input = {
  post: PostView.t,
  richtext: Nullable.t<SdkRichText.t>,
  langs: array<string>,
  alts: array<string>,
  labels: array<PostRecord.selfLabel>,
}

type result = {cid: RescriptAtproto.Identifiers.cidString, record: PostRecord.postRecord}

type recordKey = {repo: string, collection: string, rkey: string}
type current = {cid: Nullable.t<string>, value: PostRecord.postRecord}

type putInput = {
  repo: string,
  collection: string,
  rkey: string,
  record: PostRecord.postRecord,
  swapRecord: string,
}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external getRecord: Client.method<recordKey, current> = "getRecord"

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external putRecord: Client.method<putInput, Client.writeRef> = "putRecord"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: LexiconBindings.schema<PostRecord.postRecord> = "post"

@module("#/lexicons") @scope(("app", "bsky", "feed", "post"))
external postCollection: string = "$type"

@module("#/lib/api")
external resolveRT: (Client.t, SdkRichText.t) => promise<SdkRichText.t> = "resolveRT"

@module("#/lib/xrpc-error")
external matchXrpcError: (JsPromise.reason, Client.method<'a, 'b>) => option<string> =
  "matchXrpcError"

@module("#/lib/async/until")
external until: (
  int,
  float,
  (Nullable.t<'a>, JsPromise.reason) => bool,
  unit => promise<'a>,
) => promise<bool> = "until"

@get external langs: PostRecord.postRecord => Nullable.t<array<string>> = "langs"
@get external rawFacets: SdkRichText.t => Nullable.t<array<SdkRichText.facet>> = "facets"
@get external recordFacets: PostRecord.postRecord => Nullable.t<array<SdkRichText.facet>> = "facets"
@get external resultCid: result => RescriptAtproto.Identifiers.cidString = "cid"
@get external resultRecord: result => PostRecord.postRecord = "record"
@get external inputPost: input => PostView.t = "post"
@get external inputAlts: input => array<string> = "alts"

@module("#/state/cache/postShadow")
external updatePostShadowRaw: (ReactQuery.client, string, PostShadow.patch) => unknown =
  "updatePostShadow"

@get external viewEmbed: PostView.t => Nullable.t<LexiconBindings.viewEmbed> = "embed"
@get external postUri: PostView.t => RescriptAtproto.AtUri.uriString = "uri"
@obj external editPatch: (~edit: PostShadow.edit) => PostShadow.patch = ""

let deleteFalsy = (record, key, value) => {
  if !JsValue.isTruthy(value) && !JsObject.deleteProperty(record, key) {
    JsError.TypeError.throwWithMessage(`Cannot delete property '${key}' of #<Object>`)
  }
}

let useEditPostMutation = () => {
  let pdsClient = ListQueryContext.usePdsClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let queryClient = ReactQuery.useQueryClient()
  ReactQuery.useSuccessMutation({
    mutationFn: async input => {
      let post = input.post
      let richtext = input.richtext
      let langsValue = input.langs
      let alts = input.alts
      let labels = input.labels
      let uri = RescriptAtproto.AtUri.make(PostView.uri(post))
      let repo = RescriptAtproto.AtUri.host(uri)
      let collection = postCollection
      let rkey = RescriptAtproto.AtUri.rkey(uri)
      // Edit the PDS record, swapping on the original composer CID.
      let current = await Client.call(pdsClient, getRecord, {repo, collection, rkey})
      if (
        current.cid !== Nullable.make(PostView.cid(post)) ||
          !LexiconBindings.isType(postSchema, current.value)
      ) {
        JsExn.throw(postChangedError())
      }
      let original = current.value
      let text = ref(original.text)
      let facets = ref(recordFacets(original))
      if JsValue.isTruthy(richtext) {
        let rt = await resolveRT(appviewClient, Nullable.getUnsafe(richtext))
        text.contents = SdkRichText.text(rt)
        facets.contents =
          switch rawFacets(rt) {
          | Nullable.Value(values) if JsValue.isTruthy(JsArray.rawLength(values)) => rawFacets(rt)
          | _ => Nullable.undefined
          }
      }
      let record = JsObject.copyWithOverrides(
        original,
        {
          "text": text.contents,
          "facets": facets.contents,
          "langs": JsValue.isTruthy(JsArray.rawLength(langsValue))
            ? Nullable.make(langsValue)
            : Nullable.undefined,
          "embed": PostRecord.withImageAltText(original.embed, alts),
          "labels": PostRecord.withAddedSelfLabels(original, labels),
        },
      )
      deleteFalsy(record, "facets", record.facets)
      deleteFalsy(record, "langs", langs(record))
      deleteFalsy(record, "labels", record.labels)
      let {cid} = await Client.call(
        pdsClient,
        putRecord,
        {repo, collection, rkey, record, swapRecord: PostView.cid(post)},
      )->JsPromise.catchValue(error => {
        if matchXrpcError(error, putRecord) === Some("InvalidSwap") {
          JsExn.throw(postChangedError())
        }
        JsExn.throw(error)
      })
      // The PDS accepts any update: wait for the AppView to show the committed CID.
      let accepted = await until(
        15,
        1000.0,
        (response, _) => {
          let observedCid = switch response {
          | Nullable.Value(response) =>
            switch JsArray.getNullable(response.ResolveApiUi.posts, 0) {
            | Nullable.Value(post) => Nullable.make(PostView.cid(post))
            | _ => Nullable.undefined
            }
          | _ => Nullable.undefined
          }
          observedCid === Nullable.make(RescriptAtproto.Identifiers.cidToString(cid))
        },
        () => Client.call(appviewClient, ResolveApiUi.getPosts, {uris: [postUri(post)]}),
      )
      if !accepted {
        UnconfirmedEdits.markEditUnconfirmed(PostView.uri(post))
        JsExn.throw(editNotConfirmedError())
      }
      {cid, record}
    },
    onSuccess: (result, input) => {
      let cid = resultCid(result)
      let record = resultRecord(result)
      let post = inputPost(input)
      let alts = inputAlts(input)
      updatePostShadowRaw(
        queryClient,
        PostView.uri(post),
        editPatch(
          ~edit={
            cid,
            record: JsValue.toUnknown(record),
            editedAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
            embed: JsValue.toUnknown(PostRecord.withViewImageAltText(viewEmbed(post), alts)),
          },
        ),
      )->ignore
    },
  })
}
