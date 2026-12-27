type opts = {enabled?: bool, ignoreFilterFor?: string}
type result = ReactQuery.SelectedInfinite.selectedInfiniteResult<LegacyPostFeedTypes.data>
let \"RQKEY_ROOT": string

let \"RQKEY": (
  string,
  option<LegacyPostFeedTypes.params>,
) => (string, string, LegacyPostFeedTypes.params)

let usePostFeedQuery: (string, option<LegacyPostFeedTypes.params>, option<opts>) => result
let pollLatest: option<LegacyPostFeedTypes.page> => promise<option<bool>>
let resetPostsFeedQueries: (ReactQuery.client, option<float>) => unit
let resetProfilePostsQueries: (ReactQuery.client, string, option<float>) => unit
let isFeedPostSlice: 'a => bool

let findAllPostsInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<RescriptAtproto.PostView.t, unit, unit>

let findAllProfilesInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<ProfileModeration.view, unit, unit>

let findPostNumberingInQueryData: (ReactQuery.client, string) => option<FeedSlice.numbering>
