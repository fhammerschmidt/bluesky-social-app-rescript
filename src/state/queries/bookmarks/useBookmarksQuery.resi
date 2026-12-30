type subject = {uri: string, cid: string}
type bookmark = {createdAt: string, subject: subject, item: unknown}
type page = {bookmarks: array<bookmark>, cursor: option<string>}
type deleteParams = {uri: string}
let bookmarksQueryKeyRoot: string
let createBookmarksQueryKey: unit => array<string>
let useBookmarksQuery: unit => ReactQuery.infiniteQueryResult<page>
let truncateAndInvalidate: ReactQuery.client => promise<unit>
let optimisticallySaveBookmark: (ReactQuery.client, RescriptAtproto.PostView.t) => promise<unit>
let optimisticallyDeleteBookmark: (ReactQuery.client, deleteParams) => promise<unit>

let findAllPostsInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<RescriptAtproto.PostView.t, unit, unit>

type bookmarkItem =
  Post(RescriptAtproto.PostView.t) | Unavailable(RescriptAtproto.PostView.unavailable)

let classifyBookmark: bookmark => option<bookmarkItem>
