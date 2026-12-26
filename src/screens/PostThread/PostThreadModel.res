type context = Context.t

type state = {
  isFetching: bool,
  isPlaceholderData: bool,
  error: Nullable.t<JsPromise.reason>,
  sort: HeaderDropdown.sort,
  view: HeaderDropdown.view,
  otherItemsVisible: bool,
}

type threadgate = {record: Nullable.t<PostPresentationUi.threadgateRecord>}
type data = {items: array<ThreadPaging.item>, threadgate: Nullable.t<threadgate>}

type actions = {
  insertReplies: (string, array<ThreadPostPresentation.postedThreadItem>) => unit,
  refetch: unit => promise<unknown>,
  setSort: HeaderDropdown.sort => unit,
  setView: HeaderDropdown.view => unit,
}

type thread = {context: context, state: state, data: data, actions: actions}
type row = {item: ThreadPaging.item, index: float}

@send
external insertRepliesResult: (
  actions,
  string,
  array<ThreadPostPresentation.postedThreadItem>,
) => unknown = "insertReplies"

@send external setSortResult: (actions, HeaderDropdown.sort) => unknown = "setSort"
@send external setViewResult: (actions, HeaderDropdown.view) => unknown = "setView"
