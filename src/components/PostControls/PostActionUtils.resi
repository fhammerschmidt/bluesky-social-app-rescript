type queue = unit => promise<unknown>
@send external sendRaw: (FeedFeedback.itemFeedback, Nullable.t<string>) => unknown = "send"

@module("#/state/queries/post")
external usePostRepostMutationQueue: (
  RescriptAtproto.PostView.t,
  Nullable.t<FeedFeedback.via>,
  Nullable.t<string>,
  BookmarkButton.logContext,
) => (queue, queue) = "usePostRepostMutationQueue"

let viewerValue: (
  RescriptAtproto.PostView.t,
  RescriptAtproto.PostView.viewer => Nullable.t<'a>,
) => Nullable.t<'a>

let isBlocked: RescriptAtproto.PostView.t => bool
let warn: (Lingui.descriptor => string) => unit
let onQueueFailure: JsPromise.reason => unit

@get external isBookmarkedValue: BookmarkButton.result => bool = "isBookmarked"

@get
external toggleBookmarkValue: BookmarkButton.result => unit => promise<
  option<BookmarkButton.saved>,
> = "toggleBookmark"
