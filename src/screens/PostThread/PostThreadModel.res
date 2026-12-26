type context

type state = {
  view: HeaderDropdown.view,
  sort: HeaderDropdown.sort,
  otherItemsVisible: bool,
  isFetching: bool,
  isPlaceholderData: bool,
  error: Nullable.t<JsPromise.reason>,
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
type options = {anchor: string}
@module("#/state/queries/usePostThread") external usePostThread: options => thread = "usePostThread"

module ContextProvider = {
  type props = {context: context, children: React.element}

  @module("#/state/queries/usePostThread")
  external make: React.component<props> = "PostThreadContextProvider"
}

@send
external insertRepliesResult: (
  actions,
  string,
  array<ThreadPostPresentation.postedThreadItem>,
) => unknown = "insertReplies"

@send external setSortResult: (actions, HeaderDropdown.sort) => unknown = "setSort"
@send external setViewResult: (actions, HeaderDropdown.view) => unknown = "setView"
