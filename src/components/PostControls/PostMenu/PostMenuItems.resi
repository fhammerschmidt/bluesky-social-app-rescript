type props = {
  testID: string,
  post: RescriptAtproto.PostView.t,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  timestamp: string,
  threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  onShowLess: Nullable.t<FeedFeedbackQueue.interaction => unit>,
  logContext: BookmarkButton.logContext,
  forceGoogleTranslate: bool,
  includeControls: Nullable.t<bool>,
}

let \"PostMenuItems": React.component<props>
let make: React.component<props>
