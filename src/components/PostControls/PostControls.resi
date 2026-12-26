type logContext = BookmarkButton.logContext
type variant = [#compact | #normal | #large]

type props = {
  big?: bool,
  post: RescriptAtproto.PostView.t,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  style?: NativeStyle.t,
  onPressReply: unit => unit,
  onPostReply?: Nullable.t<string> => unit,
  logContext: logContext,
  threadgateRecord?: PostPresentationUi.threadgateRecord,
  postNumbering?: ThreadItemPostNumber.numbering,
  onShowLess?: FeedFeedbackQueue.interaction => unit,
  variant?: variant,
  forceGoogleTranslate?: bool,
}

@obj
external feedProps: (
  ~post: RescriptAtproto.PostView.t,
  ~record: PostPresentationUi.postRecord,
  ~richText: SdkRichText.t,
  ~onPressReply: unit => unit,
  ~logContext: logContext,
  ~threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  ~postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
  ~onShowLess: Nullable.t<FeedFeedbackQueue.interaction => unit>,
) => props = ""

let \"PostControls": React.component<props>
let make: React.component<props>
type skeletonProps = {big?: bool, style?: NativeStyle.t, variant?: variant}
let \"PostControlsSkeleton": React.component<skeletonProps>
