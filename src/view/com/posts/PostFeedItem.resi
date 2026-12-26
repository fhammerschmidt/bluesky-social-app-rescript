type props = {
  post: RescriptAtproto.PostView.t,
  record: PostPresentationUi.postRecord,
  postNumbering?: ThreadItemPostNumber.numbering,
  reason: Nullable.t<PostFeedReason.reason>,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
  moderation: ProfileModeration.decision,
  parentAuthor: Nullable.t<PostRepliedTo.profile>,
  showReplyTo: bool,
  isThreadChild?: bool,
  isThreadLastChild?: bool,
  isThreadParent?: bool,
  hideTopBorder?: bool,
  isParentBlocked?: bool,
  isParentNotFound?: bool,
  rootPost: RescriptAtproto.PostView.t,
  onShowLess?: FeedFeedbackQueue.interaction => unit,
}

let \"PostFeedItem": React.component<props>
let make: React.component<props>
