type post = RescriptAtproto.PostView.t
type quoteUri = RescriptAtproto.AtUri.uriString
type quoteInput = {post: post, quoteUri: quoteUri, action: [#detach | #reattach]}
let useToggleQuoteDetachmentMutation: unit => ReactQuery.variableMutationResult<quoteInput, unit>
let getPostgateRecord: PostgateRecordApi.request => promise<Nullable.t<PostgateRecordApi.record>>
let writePostgateRecord: PostgateRecordApi.writeRequest => promise<unit>

let upsertPostgate: (
  PostgateRecordApi.request,
  Nullable.t<PostgateRecordApi.record> => promise<Nullable.t<PostgateRecordApi.record>>,
) => promise<unit>

let createPostgateQueryKey: string => array<string>

let usePostgateQuery: PostgateQueries.queryInput => ReactQuery.fullQueryResult<
  Null.t<PostgateQueries.record>,
>

let useWritePostgateMutation: unit => ReactQuery.variableMutationResult<
  PostgateQueries.writeInput,
  unit,
>

let useToggleQuotepostEnabledMutation: unit => ReactQuery.variableMutationResult<
  PostgateQueries.toggleInput,
  unit,
>
