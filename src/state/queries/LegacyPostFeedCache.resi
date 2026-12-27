let root: string

let key: (
  string,
  option<LegacyPostFeedTypes.params>,
) => (string, string, LegacyPostFeedTypes.params)

let findAllPostsInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<RescriptAtproto.PostView.t, unit, unit>

let findAllProfilesInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<ProfileModeration.view, unit, unit>

let findPostNumberingInQueryData: (ReactQuery.client, string) => option<FeedSlice.numbering>
let isFeedPostSlice: 'a => bool
