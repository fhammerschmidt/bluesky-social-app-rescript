type props = {
  testID: string,
  post: RescriptAtproto.PostView.t,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  style?: NativeStyle.t,
  hitSlop?: NativeEvents.hitSlop,
  size?: [#lg | #md | #sm],
  timestamp: string,
  threadgateRecord?: Null.t<PostPresentationUi.threadgateRecord>,
  postNumbering?: Null.t<ThreadItemPostNumber.numbering>,
  onShare: unit => unknown,
  logContext: BookmarkButton.logContext,
}
