type props = {
  testID: string,
  post: RescriptAtproto.PostView.t,
  big?: bool,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  timestamp: string,
  threadgateRecord?: PostPresentationUi.threadgateRecord,
  postNumbering?: ThreadItemPostNumber.numbering,
  onShare: unit => unit,
  hitSlop?: NativeEvents.insets,
  logContext: BookmarkButton.logContext,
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
  ~postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
  ~onShare: unit => unit,
  ~hitSlop: NativeEvents.insets,
  ~logContext: BookmarkButton.logContext,
) => props = ""

let \"ShareMenuButton": React.component<props>
let make: React.component<props>
