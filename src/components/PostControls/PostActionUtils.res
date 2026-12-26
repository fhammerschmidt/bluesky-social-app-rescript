module PostView = RescriptAtproto.PostView

type queue = unit => promise<unknown>
@send external sendRaw: (FeedFeedback.itemFeedback, Nullable.t<string>) => unknown = "send"

@module("#/state/queries/post")
external usePostRepostMutationQueue: (
  PostView.t,
  Nullable.t<FeedFeedback.via>,
  Nullable.t<string>,
  BookmarkButton.logContext,
) => (queue, queue) = "usePostRepostMutationQueue"

let viewerValue = (post, read) =>
  switch PostView.viewer(post) {
  | Nullable.Value(viewer) => read(viewer)
  | _ => Nullable.undefined
  }

let isBlocked = post => {
  let blocking = read =>
    switch ProfileModeration.viewer(PostModeration.author(post)) {
    | Nullable.Value(viewer) => read(viewer)->JsValue.isTruthy
    | _ => false
    }
  blocking(ProfileModeration.blocking) ||
  blocking(ProfileModeration.blockedBy) ||
  blocking(ProfileModeration.blockingByList)
}

let warn = translate =>
  RescriptUi.Toast.showRaw(
    JsValue.toUnknown(translate(Lingui.msgTag`Cannot interact with a blocked user`)),
    {kind: #warning},
  )

let onQueueFailure = reason => {
  let name = if reason === JsPromise.Null || reason === JsPromise.Undefined {
    Nullable.undefined
  } else {
    JsPromise.rawName(reason)
  }
  if name !== Nullable.make("AbortError") {
    JsExn.throw(reason)
  }
}

@get external isBookmarkedValue: BookmarkButton.result => bool = "isBookmarked"

@get
external toggleBookmarkValue: BookmarkButton.result => unit => promise<
  option<BookmarkButton.saved>,
> = "toggleBookmark"
