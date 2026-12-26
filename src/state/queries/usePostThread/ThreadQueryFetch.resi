type result = {
  thread: array<ThreadQueryModel.apiItem>,
  threadgate: Nullable.t<PostPresentationUi.threadgateView>,
  hasOtherReplies: bool,
}

type otherResponse = {thread: Nullable.t<array<ThreadQueryModel.apiItem>>}
type meta = {mutable hasOtherReplies: bool}

let fetch: (
  ReactQuery.client,
  RescriptAtproto.Client.t,
  Nullable.t<string>,
  HeaderDropdown.view,
  float,
  HeaderDropdown.sort,
  ReactQuery.queryContext<meta>,
) => promise<result>

let placeholderData: (ReactQuery.client, Nullable.t<string>) => option<result>
let makeSelect: unit => result => result
let select: result => result
let fetchOther: (RescriptAtproto.Client.t, Nullable.t<string>) => promise<otherResponse>
