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
