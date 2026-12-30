module PostView = RescriptAtproto.PostView

type props = {
  testID: string,
  post: PostView.t,
  big?: bool,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  timestamp: string,
  threadgateRecord?: Null.t<PostPresentationUi.threadgateRecord>,
  postNumbering?: Null.t<ThreadItemPostNumber.numbering>,
  onShare: unit => unit,
  hitSlop?: NativeEvents.insets,
  logContext: BookmarkButton.logContext,
}

@get
external rawThreadgate: props => Nullable.t<PostPresentationUi.threadgateRecord> =
  "threadgateRecord"

@get external rawNumbering: props => Nullable.t<ThreadItemPostNumber.numbering> = "postNumbering"
@get external rawOnShare: props => unit => unknown = "onShare"
@get external rawHitSlop: props => Nullable.t<NativeEvents.insets> = "hitSlop"

let \"ShareMenuButton" = React.component((props: props) => {
  let testID = props.testID
  let post = props.post
  let {?big} = props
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
        PostUi.metricEvent(
          analytics,
          MetricEvent.postShare,
          {
            uri: PostView.uri(post),
            authorDid: ProfileModeration.did(PostModeration.author(post)),
            logContext,
            ?feedDescriptor,
            postContext: big->Option.getOr(false) ? #thread : #feed,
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
    PostUi.metricEvent(
      analytics,
      MetricEvent.sharePressNativeShare,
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
        PostUi.metricEvent(
          analytics,
          MetricEvent.shareNativeShareResult,
          ShareMetricPayloads.nativeResult(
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
        <PostControlButton
          {...JsObject.assignTwo(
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
          )}
        />
      }}
    </ConvoUi.Trigger>
  , (label, big, hitSlop, onNativeLongPress))
  <EventStopper onKeyDown=false>
    <PostMenuAnchor.Root control=lazyMenuControl>
      {trigger}
      {if hasBeenOpen {
        <ShareMenuItems
          testID
          post
          record
          richText
          timestamp
          threadgateRecord=?{ReactElements.optionalNullProp(threadgateRecord)}
          postNumbering=?{ReactElements.optionalNullProp(postNumbering)}
          onShare
          logContext
        />
      } else {
        ReactElements.falseNode
      }}
    </PostMenuAnchor.Root>
  </EventStopper>
})

let \"ShareMenuButton" = React.memo(\"ShareMenuButton")
let make = \"ShareMenuButton"
