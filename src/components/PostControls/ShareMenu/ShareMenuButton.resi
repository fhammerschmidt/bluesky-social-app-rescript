type props = {
  testID: string,
  post: RescriptAtproto.PostView.t,
  big?: Null.t<bool>,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  timestamp: string,
  threadgateRecord?: Null.t<PostPresentationUi.threadgateRecord>,
  postNumbering?: Null.t<ThreadItemPostNumber.numbering>,
  onShare: unit => unit,
  hitSlop?: NativeEvents.insets,
  logContext: BookmarkButton.logContext,
}

let \"ShareMenuButton": React.component<props>
let make: React.component<props>
