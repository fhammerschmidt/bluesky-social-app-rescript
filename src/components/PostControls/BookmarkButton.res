module PostView = RescriptAtproto.PostView
module RenderChild = ReactElements.RenderChild

type logContext = [#FeedItem | #PostThreadItem | #Post | #ImmersiveVideo]
type entryPoint = [#BookmarkButton | #PostMenu | #ShareMenu]

type props = {
  post: PostView.t,
  big?: Null.t<bool>,
  logContext: logContext,
  hitSlop?: NativeEvents.insets,
}

type bookmarkProps = {post: PostView.t, logContext: logContext, entryPoint: entryPoint}
type saved = [#saved]
type result = {isBookmarked: bool, toggleBookmark: unit => promise<option<saved>>}

type metricData = {
  uri: string,
  authorDid: string,
  logContext: logContext,
  entryPoint: entryPoint,
  feedDescriptor: Nullable.t<string>,
}

@send
external bookmarkMetric: (
  PostUi.analytics,
  [#"post:bookmark" | #"post:unbookmark"],
  metricData,
) => unknown = "metric"

@get external rawBig: props => Nullable.t<bool> = "big"
@get external rawHitSlop: props => Nullable.t<NativeEvents.insets> = "hitSlop"

@obj
external buttonProps: (
  ~testID: string,
  ~big: Nullable.t<bool>,
  ~active: bool,
  ~activeColor: string,
  ~label: string,
  ~onPress: unit => unknown,
  ~hitSlop: Nullable.t<NativeEvents.insets>,
  ~children: RenderChild.t<PostControlButton.buttonContext>,
) => PostControlButton.props = ""

let usePostBookmark = (props: bookmarkProps) => {
  let post = props.post
  let logContext = props.logContext
  let entryPoint = props.entryPoint
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let bookmark = UseBookmarkMutation.useBookmarkMutation().mutateAsync
  let cleanError = UseCleanError.useCleanError()
  let feedback = FeedFeedback.useFeedItemFeedback()
  let feedDescriptor = feedback.feedDescriptor
  let sendUnspecced = feedback.sendUnspecced
  let isBookmarked = switch PostView.viewer(post) {
  | Nullable.Value(viewer) => JsValue.isTruthy(viewer->PostView.bookmarked)
  | _ => false
  }
  let undoLabel = translate(
    Lingui.msg({
      message: "Undo",
      context: "Button label to undo saving/removing a post from saved posts.",
    }),
  )
  let showFailure = reason => {
    let result = cleanError(reason)
    let raw = UseCleanError.rawText(result)
    let clean = UseCleanError.cleanText(result)
    let message = switch clean {
    | Nullable.Value(clean) if JsValue.isTruthy(clean) => JsValue.toUnknown(clean)
    | _ =>
      switch raw {
      | Nullable.Value(raw) if JsValue.isTruthy(raw) => JsValue.toUnknown(raw)
      | _ => JsValue.toUnknown(reason)
      }
    }
    RescriptUi.Toast.showRaw(message, {kind: #error})
  }
  let metricData = () => {
    uri: PostView.uri(post),
    authorDid: ProfileModeration.did(PostModeration.author(post)),
    logContext,
    entryPoint,
    feedDescriptor,
  }
  let save = NativeControl.createAwaitResultGuard(
    () => bookmark(Create({post: post})),
    () => {
      bookmarkMetric(analytics, #"post:bookmark", metricData())->ignore
      sendUnspecced(FeedFeedback.Save({}))
      true
    },
    reason => {
      showFailure(reason)
      false
    },
  )
  let remove = NativeControl.createAwaitGuard(
    () => bookmark(Delete({uri: PostView.uri(post)})),
    () => {
      bookmarkMetric(analytics, #"post:unbookmark", metricData())->ignore
      sendUnspecced(FeedFeedback.Unsave({}))
      RescriptUi.Toast.showDefault(
        <RescriptUi.Toast.Outer>
          <RescriptUi.Toast.Icon icon=SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded" />
          <RescriptUi.Toast.Text>
            {Lingui.trans(Lingui.msgTag`Removed from saved posts`)}
          </RescriptUi.Toast.Text>
          <RescriptUi.Toast.PromiseAction label=undoLabel onPress={() => save()}>
            {React.string(undoLabel)}
          </RescriptUi.Toast.PromiseAction>
        </RescriptUi.Toast.Outer>,
      )
    },
    showFailure,
  )
  let toggleBookmark = async () => {
    if isBookmarked {
      await remove()
      None
    } else if await save() {
      Some(#saved)
    } else {
      None
    }
  }
  {isBookmarked, toggleBookmark}
}

let \"BookmarkButton" = React.component((props: props) => {
  let post = props.post
  let big = rawBig(props)
  let logContext = props.logContext
  let hitSlop = rawHitSlop(props)
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let requireAuth = SessionAuth.useRequireAuth()
  let {isBookmarked, toggleBookmark} = usePostBookmark({
    post,
    logContext,
    entryPoint: #BookmarkButton,
  })
  React.jsx(
    PostControlButton.make,
    buttonProps(
      ~testID="postBookmarkBtn",
      ~big,
      ~active=isBookmarked,
      ~activeColor=theme.palette.primary_500,
      ~label=isBookmarked
        ? translate(Lingui.msgTag`Remove from saved posts`)
        : translate(Lingui.msgTag`Add to saved posts`),
      ~onPress=() => requireAuth(toggleBookmark),
      ~hitSlop,
      ~children=RenderChild.node(
        React.jsx(
          PostControlButton.\"PostControlButtonIcon",
          {
            icon: isBookmarked
              ? SvgIconBookmark.\"Bookmark_Filled_Corner0_Rounded"
              : SvgIconBookmark.\"Bookmark_Stroke2_Corner0_Rounded",
          },
        ),
      ),
    ),
  )
})

let \"BookmarkButton" = React.memo(\"BookmarkButton")
let make = \"BookmarkButton"
