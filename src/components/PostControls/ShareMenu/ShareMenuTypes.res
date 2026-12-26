type props = {
  testID: string,
  post: RescriptAtproto.PostView.t,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  style?: NativeStyle.t,
  hitSlop?: NativeEvents.hitSlop,
  size?: [#lg | #md | #sm],
  timestamp: string,
  threadgateRecord?: PostPresentationUi.threadgateRecord,
  postNumbering?: ThreadItemPostNumber.numbering,
  onShare: unit => unit,
  logContext: BookmarkButton.logContext,
}
