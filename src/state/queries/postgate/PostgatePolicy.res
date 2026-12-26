type record = dict<unknown>
type rule = dict<unknown>
type rules = array<rule>
let \"POSTGATE_COLLECTION" = "app.bsky.feed.postgate"

type createInput = {
  post: string,
  detachedEmbeddingUris?: array<string>,
  embeddingRules: option<rules>,
}

type mergeInput = {detachedEmbeddingUris?: array<string>, embeddingRules?: rules}
@get external inputPost: createInput => string = "post"
@get external inputDetached: createInput => option<array<string>> = "detachedEmbeddingUris"
@get external inputRules: createInput => option<rules> = "embeddingRules"
@get external recordPost: record => string = "post"
@get external recordDetached: record => option<array<string>> = "detachedEmbeddingUris"
@get external recordRules: record => option<rules> = "embeddingRules"
@get external nextDetached: mergeInput => option<array<string>> = "detachedEmbeddingUris"
@get external nextRules: mergeInput => option<rules> = "embeddingRules"
@get external ruleTag: rule => string = "$type"

let orEmpty = values => JsValue.isTruthy(values) ? Option.getUnsafe(values) : []

@obj
external makeRecord: (
  ~$type: string,
  ~createdAt: string,
  ~post: string,
  ~detachedEmbeddingUris: array<string>,
  ~embeddingRules: rules,
) => record = ""

let createPostgateRecord = input =>
  makeRecord(
    ~$type=\"POSTGATE_COLLECTION",
    ~createdAt=RescriptAtproto.Syntax.toDatetimeString(Date.make()),
    ~post=inputPost(input),
    ~detachedEmbeddingUris=orEmpty(inputDetached(input)),
    ~embeddingRules=orEmpty(inputRules(input)),
  )

let append = (dest, source) => {
  for item of Array.asIterable(orEmpty(source)) {
    dest->Array.push(item)->ignore
  }
}

let mergePostgateRecords = (prev, next) => {
  let detached = []
  append(detached, recordDetached(prev))
  append(detached, nextDetached(next))
  let detachedEmbeddingUris = detached->Set.fromArray->Set.toArray
  let combined = []
  append(combined, recordRules(prev))
  append(combined, nextRules(next))
  let embeddingRules =
    combined->JsArray.filterWithSource((rule, index, source) =>
      source->Array.findIndex(candidate => ruleTag(candidate) === ruleTag(rule)) === index
    )
  createPostgateRecord({
    post: recordPost(prev),
    detachedEmbeddingUris,
    embeddingRules: Some(embeddingRules),
  })
}

let embeddingRules = {"disableRule": {"$type": "app.bsky.feed.postgate#disableRule"}}
