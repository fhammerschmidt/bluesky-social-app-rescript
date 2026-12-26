type logContext = BookmarkButton.logContext
type variant = [#compact | #normal | #large]

type props = {
  variant?: variant,
  big?: bool,
  post: RescriptAtproto.PostView.t,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  style?: NativeStyle.t,
  onPressReply: unit => unit,
  onPostReply?: Nullable.t<string> => unit,
  logContext: logContext,
  threadgateRecord?: Null.t<PostPresentationUi.threadgateRecord>,
  postNumbering?: Null.t<ThreadItemPostNumber.numbering>,
  onShowLess?: Null.t<FeedFeedbackQueue.interaction => unit>,
  forceGoogleTranslate?: bool,
}

let \"PostControls": React.component<props>
let make: React.component<props>
type skeletonProps = {big?: bool, style?: NativeStyle.t, variant?: variant}
let \"PostControlsSkeleton": React.component<skeletonProps>
