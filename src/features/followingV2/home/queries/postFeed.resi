module Types = V2PostFeedTypes
type opts = {enabled?: bool, ignoreFilterFor?: string}
type result = ReactQuery.SelectedInfinite.selectedInfiniteResult<option<Types.data>>

type sliceOpts = {
  moderationOpts: ProfileModeration.options,
  ignoreFilterFor?: string,
  isDiscover?: bool,
}

let \"RQKEY": (string, option<Types.params>) => (string, string, Types.params)
let usePostFeedQuery: (string, option<Types.params>, option<opts>) => result
let toFeedPostSlice: (FeedSlice.t, sliceOpts) => option<FeedPostSelection.t>
let pollLatest: (option<Types.page>, Types.api) => promise<option<bool>>
let hasUnseenPosts: (option<Types.page>, array<FeedApiTypes.item>) => bool

let usePostFeedFetcher: string => Types.fetcher
let usePostFeedRefresh: (string, option<Types.params>) => V2PostFeedLifecycle.refreshResult

let usePostFeedGapFill: (
  string,
  option<Types.params>,
) => string => promise<V2PostFeedLifecycle.gapFillOutcome>

let usePostFeedSettle: (string, option<Types.params>) => option<Types.rawData> => promise<bool>

let usePostFeedPrepend: (
  string,
  option<Types.params>,
  V2PostFeedPrepend.props,
) => V2PostFeedPrepend.result

let \"PROCESS_STARTED_AT": float
let gapBelow: (array<Types.rawPage>, int) => option<V2PostFeedCache.gap>
let findGaps: array<Types.page> => Map.t<int, V2PostFeedCache.gap>
