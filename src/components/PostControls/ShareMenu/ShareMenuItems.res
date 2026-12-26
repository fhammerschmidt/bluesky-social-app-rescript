type props = ShareMenuTypes.props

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

let \"ShareMenuItems" = React.component(props =>
  React.jsx(ShareSheetItems.make, JsObject.copy(props))
)

let \"ShareMenuItems" = React.memo(\"ShareMenuItems")
let make = \"ShareMenuItems"
