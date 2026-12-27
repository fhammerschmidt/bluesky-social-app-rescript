module Types = V2PostFeedTypes

type refreshResult = {
  refresh: unit => promise<option<Types.rawPage>>,
  error: option<JsError.t>,
  isRefreshing: bool,
  isPending: unit => bool,
}

let usePostFeedRefresh: (string, option<Types.params>) => refreshResult
type gapFillOutcome = [#filled | #failed | #superseded]
let usePostFeedGapFill: (string, option<Types.params>) => string => promise<gapFillOutcome>
let usePostFeedSettle: (string, option<Types.params>) => option<Types.rawData> => promise<bool>
