type props = {
  testID: string,
  post: RescriptAtproto.PostView.t,
  big?: Null.t<bool>,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  timestamp: string,
  threadgateRecord?: Null.t<PostPresentationUi.threadgateRecord>,
  onShowLess?: Null.t<FeedFeedbackQueue.interaction => unit>,
  hitSlop?: NativeEvents.insets,
  logContext: BookmarkButton.logContext,
  forceGoogleTranslate: bool,
  includeControls?: bool,
}

let \"PostMenuButton": React.component<props>
let make: React.component<props>
