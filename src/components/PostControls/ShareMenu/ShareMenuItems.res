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

@obj
external rawProps: (
  ~testID: string,
  ~post: RescriptAtproto.PostView.t,
  ~record: PostPresentationUi.postRecord,
  ~richText: SdkRichText.t,
  ~timestamp: string,
  ~threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  ~postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
  ~onShare: unit => unknown,
  ~logContext: BookmarkButton.logContext,
) => props = ""

@module("./ShareSheetItems") external shareSheetItems: React.component<props> = "ShareSheetItems"

let \"ShareMenuItems" = React.component(props => React.jsx(shareSheetItems, JsObject.copy(props)))
let \"ShareMenuItems" = React.memo(\"ShareMenuItems")
let make = \"ShareMenuItems"
