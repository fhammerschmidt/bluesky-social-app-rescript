module Types = V2PostFeedTypes
type trigger = [#restore | #focus | #return | #interval]
type checkTrigger = [#focus | #return | #interval]

type props = {
  enabled: bool,
  topFetchedAt: option<float>,
  listAtRest: unit => promise<unit>,
  isRefreshing: unit => bool,
}

type result = {
  run: trigger => option<promise<option<Types.rawPage>>>,
  check: checkTrigger => option<promise<option<Types.rawPage>>>,
  isOwed: unit => bool,
  staged: option<V2PostFeedCache.stagedPage>,
  markRead: unit => unit,
  onBeginDrag: unit => unit,
  onPageSeen: float => unit,
}

let usePostFeedPrepend: (string, option<Types.params>, props) => result
