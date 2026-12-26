let createCacheMutator: ThreadQueryCacheMutation.options => ThreadQueryCacheMutation.mutator
let getThreadPlaceholder: (ReactQuery.client, string) => Nullable.t<ThreadQueryViews.placeholder>

let getThreadPlaceholderCandidates: (
  ReactQuery.client,
  string,
  Nullable.t<ThreadQueryViews.numbering>,
) => IterableIterator.t<ThreadQueryViews.placeholder, unit, unit>

let findAllPostsInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<RescriptAtproto.PostView.t, unit, unit>

let findAllProfilesInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<ProfileModeration.view, unit, unit>

type threadgate = PostPresentationUi.threadgateView
let useUpdatePostThreadThreadgateQueryCache: unit => threadgate => unit
