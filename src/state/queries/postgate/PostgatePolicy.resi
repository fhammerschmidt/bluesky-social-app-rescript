type record = dict<unknown>
type rule = dict<unknown>
type rules = array<rule>

type createInput = {
  post: string,
  detachedEmbeddingUris?: array<string>,
  embeddingRules: option<rules>,
}

type mergeInput = {detachedEmbeddingUris?: array<string>, embeddingRules?: rules}
let \"POSTGATE_COLLECTION": string
let createPostgateRecord: createInput => record
let mergePostgateRecords: (record, mergeInput) => record
let embeddingRules: {"disableRule": {"$type": string}}

@get external recordRules: record => option<rules> = "embeddingRules"
