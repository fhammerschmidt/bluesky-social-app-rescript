let findAllPostsInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<RescriptAtproto.PostView.t, unit, unit>

let findAllProfilesInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<ProfileModeration.view, unit, unit>

let getThreadPlaceholderCandidates: (
  ReactQuery.client,
  string,
  Nullable.t<ThreadQueryViews.numbering>,
) => IterableIterator.t<ThreadQueryViews.placeholder, unit, unit>

let getThreadPlaceholder: (ReactQuery.client, string) => Nullable.t<ThreadQueryViews.placeholder>
