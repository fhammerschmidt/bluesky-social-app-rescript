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

@get external rawBig: props => Nullable.t<bool> = "big"

@get
external rawThreadgate: props => Nullable.t<PostPresentationUi.threadgateRecord> =
  "threadgateRecord"

@get
external rawOnShowLess: props => Nullable.t<FeedFeedbackQueue.interaction => unit> = "onShowLess"

@get external rawHitSlop: props => Nullable.t<NativeEvents.insets> = "hitSlop"
@get external rawIncludeControls: props => Nullable.t<bool> = "includeControls"

let \"PostMenuButton" = React.component((props: props) => {
  let testID = props.testID
  let post = props.post
  let big = rawBig(props)
  let record = props.record
  let richText = props.richText
  let timestamp = props.timestamp
  let threadgateRecord = rawThreadgate(props)
  let onShowLess = rawOnShowLess(props)
  let hitSlop = rawHitSlop(props)
  let logContext = props.logContext
  let forceGoogleTranslate = props.forceGoogleTranslate
  let includeControls = rawIncludeControls(props)
  let {translate} = Lingui.useLingui()
  let menuControl = PostMenuAnchor.useMenuControl()
  let state = JsArray.babelPair(ReactState.useBoolState(false))
  let hasBeenOpen = JsArray.pairFirst(state)
  let setHasBeenOpen = JsArray.pairSecond(state)
  let lazyMenuControl = React.useMemo2(
    () => PostMenuAnchor.lazyControl(menuControl, setHasBeenOpen, () => ()),
    (menuControl, setHasBeenOpen),
  )
  // The original compiler caches the trigger separately from the lazy items.
  let label = translate(Lingui.msgTag`Open post options menu`)
  let trigger = React.useMemo3(() =>
    <ConvoUi.Trigger label>
      {trigger => {
        let triggerProps = trigger.props
        React.jsx(
          PostControlButton.make,
          JsObject.assignTwo(
            PostMenuAnchor.buttonStart(
              ~testID="postDropdownBtn",
              ~big,
              ~label=PostMenuAnchor.triggerLabel(triggerProps),
            ),
            triggerProps,
            PostMenuAnchor.buttonFinish(
              ~hitSlop,
              ~children=ReactElements.RenderChild.node(
                React.jsx(
                  PostControlButton.\"PostControlButtonIcon",
                  {icon: SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"},
                ),
              ),
            ),
          ),
        )
      }}
    </ConvoUi.Trigger>
  , (label, big, hitSlop))
  <EventStopper onKeyDown=false>
    <PostMenuAnchor.Root control=lazyMenuControl>
      {trigger}
      {if hasBeenOpen {
        <PostMenuItems
          testID
          post
          record
          richText
          timestamp
          threadgateRecord
          onShowLess
          logContext
          forceGoogleTranslate
          includeControls
        />
      } else {
        ReactElements.falseNode
      }}
    </PostMenuAnchor.Root>
  </EventStopper>
})

let \"PostMenuButton" = React.memo(\"PostMenuButton")
let make = \"PostMenuButton"
