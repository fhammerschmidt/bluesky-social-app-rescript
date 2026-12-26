type props = {
  testID: string,
  post: RescriptAtproto.PostView.t,
  big?: bool,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  timestamp: string,
  threadgateRecord?: PostPresentationUi.threadgateRecord,
  onShowLess?: FeedFeedbackQueue.interaction => unit,
  hitSlop?: NativeEvents.insets,
  logContext: BookmarkButton.logContext,
  forceGoogleTranslate: bool,
  includeControls?: bool,
}

@obj
external rawProps: (
  ~testID: string,
  ~post: RescriptAtproto.PostView.t,
  ~big: Nullable.t<bool>,
  ~record: PostPresentationUi.postRecord,
  ~richText: SdkRichText.t,
  ~timestamp: string,
  ~threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  ~onShowLess: Nullable.t<FeedFeedbackQueue.interaction => unit>,
  ~hitSlop: NativeEvents.insets,
  ~logContext: BookmarkButton.logContext,
  ~forceGoogleTranslate: bool,
) => props = ""

let \"PostMenuButton": React.component<props>
let make: React.component<props>
