module PostView = RescriptAtproto.PostView

type props = {
  testID: string,
  post: PostView.t,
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

@get external rawBig: props => Nullable.t<bool> = "big"

@get
external rawThreadgate: props => Nullable.t<PostPresentationUi.threadgateRecord> =
  "threadgateRecord"

@get external rawNumbering: props => Nullable.t<ThreadItemPostNumber.numbering> = "postNumbering"
@get external rawOnShare: props => unit => unknown = "onShare"
@get external rawHitSlop: props => Nullable.t<NativeEvents.insets> = "hitSlop"

type itemsProps = {
  testID: string,
  post: PostView.t,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  timestamp: string,
  threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
  onShare: unit => unknown,
  logContext: BookmarkButton.logContext,
}

@module("./ShareMenuItems") external items: React.component<itemsProps> = "ShareMenuItems"

type shareMetricData = {
  uri: string,
  authorDid: string,
  logContext: BookmarkButton.logContext,
  feedDescriptor: Nullable.t<string>,
  postContext: [#thread | #feed],
}

@send
external shareMetric: (PostUi.analytics, [#"post:share"], shareMetricData) => unknown = "metric"

type pressMetricData = {uri: string, authorDid: string, entryPoint: [#LongPress], os: string}

@send
external pressMetric: (PostUi.analytics, [#"share:press:nativeShare"], pressMetricData) => unknown =
  "metric"

type resultMetricPrefix = {uri: string, authorDid: string, entryPoint: [#LongPress]}
type resultMetricData

@val @scope("Object")
external mergeResult: (resultMetricPrefix, Sharing.shareResult) => resultMetricData = "assign"

@send
external resultMetric: (
  PostUi.analytics,
  [#"share:nativeShare:result"],
  resultMetricData,
) => unknown = "metric"

@obj
external rawProps: (
  ~testID: string,
  ~post: PostView.t,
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

let \"ShareMenuButton" = React.component((props: props) => {
  let testID = props.testID
  let post = props.post
  let big = rawBig(props)
  let record = props.record
  let richText = props.richText
  let timestamp = props.timestamp
  let threadgateRecord = rawThreadgate(props)
  let postNumbering = rawNumbering(props)
  let onShare = rawOnShare(props)
  let hitSlop = rawHitSlop(props)
  let logContext = props.logContext
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let feedDescriptor = FeedFeedback.useFeedFeedbackContext().feedDescriptor
  let menuControl = PostMenuAnchor.useMenuControl()
  let state = JsArray.babelPair(ReactState.useBoolState(false))
  let hasBeenOpen = JsArray.pairFirst(state)
  let setHasBeenOpen = JsArray.pairSecond(state)
  let lazyMenuControl = ReactState.useMemo8(() =>
    PostMenuAnchor.lazyControl(
      menuControl,
      setHasBeenOpen,
      () => {
        shareMetric(
          analytics,
          #"post:share",
          {
            uri: PostView.uri(post),
            authorDid: ProfileModeration.did(PostModeration.author(post)),
            logContext,
            feedDescriptor,
            postContext: JsValue.isTruthy(big) ? #thread : #feed,
          },
        )->ignore
      },
    )
  , (
    analytics,
    menuControl,
    setHasBeenOpen,
    big,
    logContext,
    feedDescriptor,
    PostView.uri(post),
    ProfileModeration.did(PostModeration.author(post)),
  ))
  let onNativeLongPress = () => {
    pressMetric(
      analytics,
      #"share:press:nativeShare",
      {
        uri: PostView.uri(post),
        authorDid: ProfileModeration.did(PostModeration.author(post)),
        entryPoint: #LongPress,
        os: NativeApi.Platform.os,
      },
    )->ignore
    let uri = RescriptAtproto.AtUri.make(PostView.uri(post))
    let href = PostUi.makeProfileLink(
      PostModeration.author(post),
      ["post", RescriptAtproto.AtUri.rkey(uri)],
    )
    let url = UrlHelpers.toShareUrl(href)
    Sharing.shareUrl(url)
    ->JsPromise.thenDo(result => {
      switch result {
      | Some(result) if JsValue.isTruthy(result) =>
        resultMetric(
          analytics,
          #"share:nativeShare:result",
          mergeResult(
            {
              uri: PostView.uri(post),
              authorDid: ProfileModeration.did(PostModeration.author(post)),
              entryPoint: #LongPress,
            },
            result,
          ),
        )->ignore
      | _ => ()
      }
    })
    ->ignore
    onShare()->ignore
  }
  // The original compiler caches the trigger separately from the lazy items.
  let label = translate(Lingui.msgTag`Open share menu`)
  let trigger = React.useMemo4(() =>
    <ConvoUi.Trigger label>
      {trigger => {
        let triggerProps = trigger.props
        React.jsx(
          PostControlButton.make,
          JsObject.assignTwo(
            PostMenuAnchor.buttonStart(
              ~testID="postShareBtn",
              ~big,
              ~label=PostMenuAnchor.triggerLabel(triggerProps),
            ),
            triggerProps,
            PostMenuAnchor.shareFinish(
              ~onLongPress=RescriptUi.nativeCallback(onNativeLongPress),
              ~hitSlop,
              ~children=ReactElements.RenderChild.node(
                React.jsx(
                  PostControlButton.\"PostControlButtonIcon",
                  {icon: SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"},
                ),
              ),
            ),
          ),
        )
      }}
    </ConvoUi.Trigger>
  , (label, big, hitSlop, onNativeLongPress))
  <EventStopper onKeyDown=false>
    <PostMenuAnchor.Root control=lazyMenuControl>
      {trigger}
      {if hasBeenOpen {
        React.jsx(
          items,
          {
            testID,
            post,
            record,
            richText,
            timestamp,
            threadgateRecord,
            postNumbering,
            onShare,
            logContext,
          },
        )
      } else {
        ReactElements.falseNode
      }}
    </PostMenuAnchor.Root>
  </EventStopper>
})

let \"ShareMenuButton" = React.memo(\"ShareMenuButton")
let make = \"ShareMenuButton"
