module Style = NativeStyle
module PostView = RescriptAtproto.PostView
module RenderChild = ReactElements.RenderChild

type logContext = BookmarkButton.logContext
type variant = [#compact | #normal | #large]

type props = {
  big?: bool,
  post: PostView.t,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  style?: Style.t,
  onPressReply: unit => unit,
  onPostReply?: Nullable.t<string> => unit,
  logContext: logContext,
  threadgateRecord?: PostPresentationUi.threadgateRecord,
  postNumbering?: ThreadItemPostNumber.numbering,
  onShowLess?: FeedFeedbackQueue.interaction => unit,
  variant?: variant,
  forceGoogleTranslate?: bool,
}

@obj
external feedProps: (
  ~post: PostView.t,
  ~record: PostPresentationUi.postRecord,
  ~richText: SdkRichText.t,
  ~onPressReply: unit => unit,
  ~logContext: logContext,
  ~threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  ~postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
  ~onShowLess: Nullable.t<FeedFeedbackQueue.interaction => unit>,
) => props = ""

@get external rawBig: props => Nullable.t<bool> = "big"
@get external rawStyle: props => Style.t = "style"
@get external rawVariant: props => Nullable.t<variant> = "variant"
@get external rawOnPostReply: props => Nullable.t<Nullable.t<string> => unit> = "onPostReply"

@get
external rawThreadgate: props => Nullable.t<PostPresentationUi.threadgateRecord> =
  "threadgateRecord"

@get external rawNumbering: props => Nullable.t<ThreadItemPostNumber.numbering> = "postNumbering"

@get
external rawOnShowLess: props => Nullable.t<FeedFeedbackQueue.interaction => unit> = "onShowLess"

type queue = unit => promise<unknown>
@send external sendRaw: (FeedFeedback.itemFeedback, Nullable.t<string>) => unknown = "send"

@module("#/state/queries/post")
external usePostLikeMutationQueue: (
  PostView.t,
  Nullable.t<FeedFeedback.via>,
  Nullable.t<string>,
  logContext,
) => (queue, queue) = "usePostLikeMutationQueue"

@module("#/state/queries/post")
external usePostRepostMutationQueue: (
  PostView.t,
  Nullable.t<FeedFeedback.via>,
  Nullable.t<string>,
  logContext,
) => (queue, queue) = "usePostRepostMutationQueue"

type quoteParams = {
  quote: PostView.t,
  onPost: Nullable.t<Nullable.t<string> => unit>,
  logContext: [#QuotePost],
}

type composer = {openComposer: quoteParams => unknown}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

type progressGuide = {captureAction: [#like] => unit}

@module("#/state/shell/progress-guide")
external useProgressGuideControls: unit => progressGuide = "useProgressGuideControls"

type metricData = {
  uri: string,
  authorDid: string,
  logContext: logContext,
  feedDescriptor: Nullable.t<string>,
}

@send
external postMetric: (
  PostUi.analytics,
  [#"post:clickQuotePost" | #"post:clickReply"],
  metricData,
) => unknown = "metric"

let viewerValue = (post, read) =>
  switch PostView.viewer(post) {
  | Nullable.Value(viewer) => read(viewer)
  | _ => Nullable.undefined
  }

let useSecondaryControlSpacingStyles = (variant, big, gtPhone) => React.useMemo3(() => {
    let gap = variant !== Nullable.make(#compact) ? RescriptUi.gapValue(RescriptUi.gapXs) : 0.0
    let gap = JsValue.isTruthy(big) || gtPhone ? RescriptUi.gapValue(RescriptUi.gapSm) : gap
    Style.Object(dict{"gap": JsValue.toUnknown(gap)})
  }, (variant, big, gtPhone))

let isBlocked = post => {
  let blocking = read =>
    switch ProfileModeration.viewer(PostModeration.author(post)) {
    | Nullable.Value(viewer) => read(viewer)->JsValue.isTruthy
    | _ => false
    }
  blocking(ProfileModeration.blocking) ||
  blocking(ProfileModeration.blockedBy) ||
  blocking(ProfileModeration.blockingByList)
}

let warn = translate =>
  RescriptUi.Toast.showRaw(
    JsValue.toUnknown(translate(Lingui.msgTag`Cannot interact with a blocked user`)),
    {kind: #warning},
  )

let onQueueFailure = reason => {
  let name = if reason === JsPromise.Null || reason === JsPromise.Undefined {
    Nullable.undefined
  } else {
    JsPromise.rawName(reason)
  }
  if name !== Nullable.make("AbortError") {
    JsExn.throw(reason)
  }
}

let noOp = () => ()

let defaultCount = count =>
  switch count {
  | Nullable.Value(count) => count
  | _ => 0.0
  }

let pluralCount = count => JsValue.isTruthy(count) ? Nullable.getUnsafe(count) : 0.0

@obj
external replyButtonProps: (
  ~testID: string,
  ~onPress: option<unit => unknown>,
  ~label: string,
  ~big: Nullable.t<bool>,
  ~children: RenderChild.t<PostControlButton.buttonContext>,
) => PostControlButton.props = ""

@obj
external likeButtonProps: (
  ~testID: string,
  ~big: Nullable.t<bool>,
  ~active: bool,
  ~activeColor: string,
  ~onPress: unit => unknown,
  ~label: string,
  ~children: RenderChild.t<PostControlButton.buttonContext>,
) => PostControlButton.props = ""

@obj
external repostProps: (
  ~isReposted: bool,
  ~repostCount: float,
  ~onRepost: unit => unit,
  ~onQuote: unit => unit,
  ~big: Nullable.t<bool>,
  ~embeddingDisabled: bool,
) => RepostButton.props = ""

@obj
external bookmarkProps: (
  ~post: PostView.t,
  ~big: Nullable.t<bool>,
  ~logContext: logContext,
  ~hitSlop: NativeEvents.insets,
) => BookmarkButton.props = ""

type likeIconProps = {isLiked: bool, big: Nullable.t<bool>, hasBeenToggled: bool}

@module("#/lib/custom-animations/LikeIcon")
external animatedLikeIcon: React.component<likeIconProps> = "AnimatedLikeIcon"

@obj
external countTextProps: (
  ~testID: string,
  ~children: React.element,
) => PostControlButton.textProps = ""

type countProps = {count: float}

type countWheelProps = {
  count: float,
  isToggled: bool,
  hasBeenToggled: bool,
  renderCount: countProps => React.element,
}

@module("#/lib/custom-animations/CountWheel")
external countWheel: React.component<countWheelProps> = "CountWheel"

type shareMenuProps = {
  testID: string,
  post: PostView.t,
  big: Nullable.t<bool>,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  timestamp: string,
  threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
  onShare: unit => unit,
  hitSlop: NativeEvents.insets,
  logContext: logContext,
}

@module("./ShareMenu") external shareMenuButton: React.component<shareMenuProps> = "ShareMenuButton"

type postMenuProps = {
  testID: string,
  post: PostView.t,
  big: Nullable.t<bool>,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  timestamp: string,
  threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  onShowLess: Nullable.t<FeedFeedbackQueue.interaction => unit>,
  hitSlop: NativeEvents.insets,
  logContext: logContext,
  forceGoogleTranslate: bool,
}

@module("./PostMenu") external postMenuButton: React.component<postMenuProps> = "PostMenuButton"

// Preserve the original React Compiler cache keys for the two native async
// actions: the returned callback remains stable across unrelated state updates.
let useLikeAction =
  @directive("'use no memo'") (
    post,
    blocked,
    translate,
    feedItem: FeedFeedback.itemFeedback,
    captureAction,
    setHasLikeIconBeenToggled,
    queueLike,
    queueUnlike,
  ) => {
    let like = viewerValue(post, PostView.like)
    React.useMemo7(() =>
      NativeControl.createSelectedAwaitGuard(() => {
        if blocked {
          warn(translate)
          None
        } else {
          let existingLike = viewerValue(post, PostView.like)
          Some({
            start: () => {
              setHasLikeIconBeenToggled(true)
              if !JsValue.isTruthy(existingLike) {
                feedItem.send(Nullable.make("app.bsky.feed.defs#interactionLike"))
                captureAction(#like)
                queueLike()
              } else {
                queueUnlike()
              }
            },
            onSuccess: noOp,
            onFailure: onQueueFailure,
          })
        }
      })
    , (translate, captureAction, feedItem, blocked, like, queueLike, queueUnlike))
  }

let useRepostAction =
  @directive("'use no memo'") (
    post,
    blocked,
    translate,
    feedItem: FeedFeedback.itemFeedback,
    queueRepost,
    queueUnrepost,
  ) => {
    let repost = viewerValue(post, PostView.repost)
    React.useMemo6(() =>
      NativeControl.createSelectedAwaitGuard(() => {
        if blocked {
          warn(translate)
          None
        } else {
          let existingRepost = viewerValue(post, PostView.repost)
          Some({
            start: () => {
              if !JsValue.isTruthy(existingRepost) {
                feedItem.send(Nullable.make("app.bsky.feed.defs#interactionRepost"))
                queueRepost()
              } else {
                queueUnrepost()
              }
            },
            onSuccess: noOp,
            onFailure: onQueueFailure,
          })
        }
      })
    , (translate, feedItem, blocked, repost, queueRepost, queueUnrepost))
  }

let \"PostControls" = React.component((props: props) => {
  let big = rawBig(props)
  let post = props.post
  let record = props.record
  let richText = props.richText
  let style = rawStyle(props)
  let onPressReply = props.onPressReply
  let onPostReply = rawOnPostReply(props)
  let logContext = props.logContext
  let threadgateRecord = rawThreadgate(props)
  let postNumbering = rawNumbering(props)
  let onShowLess = rawOnShowLess(props)
  let variant = rawVariant(props)
  let forceGoogleTranslate = props.forceGoogleTranslate->Option.getOr(false)
  let analytics = PostUi.useAnalytics()
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let openComposer = useOpenComposer().openComposer
  let feedItem = FeedFeedback.useFeedItemFeedback()
  let feedDescriptor = feedItem.feedDescriptor
  let via = () =>
    switch feedItem.item {
    | Nullable.Value(item) => item.via
    | _ => Nullable.undefined
    }
  let likeQueue = JsArray.babelPair(
    usePostLikeMutationQueue(post, via(), feedDescriptor, logContext),
  )
  let queueLike = JsArray.pairFirst(likeQueue)
  let queueUnlike = JsArray.pairSecond(likeQueue)
  let repostQueue = JsArray.babelPair(
    usePostRepostMutationQueue(post, via(), feedDescriptor, logContext),
  )
  let queueRepost = JsArray.pairFirst(repostQueue)
  let queueUnrepost = JsArray.pairSecond(repostQueue)
  let requireAuth = SessionAuth.useRequireAuth()
  let captureAction = useProgressGuideControls().captureAction
  let blocked = isBlocked(post)
  let replyDisabled = viewerValue(post, PostView.replyDisabled)
  let {gtPhone} = RescriptUi.useBreakpoints()
  let formatPostStatCount = PostControlUtils.useFormatPostStatCount()
  let toggledState = JsArray.babelPair(ReactState.useBoolState(false))
  let hasLikeIconBeenToggled = JsArray.pairFirst(toggledState)
  let setHasLikeIconBeenToggled = JsArray.pairSecond(toggledState)
  let onPressToggleLike = useLikeAction(
    post,
    blocked,
    translate,
    feedItem,
    captureAction,
    setHasLikeIconBeenToggled,
    queueLike,
    queueUnlike,
  )
  let onRepost = useRepostAction(post, blocked, translate, feedItem, queueRepost, queueUnrepost)
  let metricData = () => {
    uri: PostView.uri(post),
    authorDid: ProfileModeration.did(PostModeration.author(post)),
    logContext,
    feedDescriptor,
  }
  let onQuote = () => {
    if blocked {
      warn(translate)
    } else {
      feedItem.send(Nullable.make("app.bsky.feed.defs#interactionQuote"))
      postMetric(analytics, #"post:clickQuotePost", metricData())->ignore
      openComposer({quote: post, onPost: onPostReply, logContext: #QuotePost})->ignore
    }
  }
  let onShare = () =>
    sendRaw(feedItem, Nullable.make("app.bsky.feed.defs#interactionShare"))->ignore
  let secondaryControlSpacingStyles = useSecondaryControlSpacingStyles(variant, big, gtPhone)
  let bigValue = JsValue.isTruthy(big)
  <NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.justifyBetween,
      RescriptUi.alignCenter,
      bigValue ? Style.False : RescriptUi.pt2xs,
      RescriptUi.gapMd,
      style,
    ])}
  >
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.flex1,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(320.0)}),
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.alignStart,
          Style.Object(dict{"marginLeft": JsValue.toUnknown(bigValue ? -2.0 : -6.0)}),
          JsValue.isTruthy(replyDisabled)
            ? Style.Object(dict{"opacity": JsValue.toUnknown(0.6)})
            : Style.Undefined,
        ])}
      >
        {React.jsxs(
          PostControlButton.make,
          replyButtonProps(
            ~testID="replyBtn",
            ~onPress=JsValue.isTruthy(replyDisabled)
              ? None
              : Some(
                  () =>
                    requireAuth(() => {
                      postMetric(analytics, #"post:clickReply", metricData())->ignore
                      onPressReply()
                      JsValue.toUnknown()
                    }),
                ),
            ~label=translate(
              Lingui.msg({
                message: Lingui.macroTemplate`Reply (${Lingui.Text(
                  Lingui.pluralText(
                    pluralCount(PostView.replyCount(post)),
                    {one: "# reply", other: "# replies"},
                  ),
                )})`,
                comment: "Accessibility label for the reply button, verb form followed by number of replies and noun form",
              }),
            ),
            ~big,
            ~children=RenderChild.node(
              React.array([
                React.jsx(
                  PostControlButton.\"PostControlButtonIcon",
                  {icon: SvgIconReply.\"Reply_Stroke2_Corner0_Rounded"},
                ),
                if (
                  PostView.replyCount(post) !== Nullable.undefined &&
                    Nullable.getUnsafe(PostView.replyCount(post)) > 0.0
                ) {
                  React.jsx(
                    PostControlButton.\"PostControlButtonText",
                    {
                      children: React.string(
                        formatPostStatCount(Nullable.getUnsafe(PostView.replyCount(post))),
                      ),
                    },
                  )
                } else {
                  ReactElements.falseNode
                },
              ]),
            ),
          ),
        )}
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.alignStart])}>
        {React.jsx(
          RepostButton.make,
          repostProps(
            ~isReposted=JsValue.isTruthy(viewerValue(post, PostView.repost)),
            ~repostCount=defaultCount(PostView.repostCount(post)) +
            defaultCount(PostView.quoteCount(post)),
            ~onRepost=() => onRepost()->ignore,
            ~onQuote,
            ~big,
            ~embeddingDisabled=JsValue.isTruthy(
              viewerValue(post, viewer => viewer.embeddingDisabled),
            ),
          ),
        )}
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.alignStart])}>
        {React.jsxs(
          PostControlButton.make,
          likeButtonProps(
            ~testID="likeBtn",
            ~big,
            ~active=JsValue.isTruthy(viewerValue(post, PostView.like)),
            ~activeColor=RescriptUi.pink(theme.palette),
            ~onPress=() => requireAuth(() => JsValue.toUnknown(onPressToggleLike())),
            ~label=if JsValue.isTruthy(viewerValue(post, PostView.like)) {
              translate(
                Lingui.msg({
                  message: Lingui.macroTemplate`Unlike (${Lingui.Text(
                    Lingui.pluralText(
                      pluralCount(PostView.likeCount(post)),
                      {one: "# like", other: "# likes"},
                    ),
                  )})`,
                  comment: "Accessibility label for the like button when the post has been liked, verb followed by number of likes and noun",
                }),
              )
            } else {
              translate(
                Lingui.msg({
                  message: Lingui.macroTemplate`Like (${Lingui.Text(
                    Lingui.pluralText(
                      pluralCount(PostView.likeCount(post)),
                      {one: "# like", other: "# likes"},
                    ),
                  )})`,
                  comment: "Accessibility label for the like button when the post has not been liked, verb form followed by number of likes and noun form",
                }),
              )
            },
            ~children=RenderChild.node(
              React.array([
                React.jsx(
                  animatedLikeIcon,
                  {
                    isLiked: JsValue.isTruthy(viewerValue(post, PostView.like)),
                    big,
                    hasBeenToggled: hasLikeIconBeenToggled,
                  },
                ),
                React.jsx(
                  countWheel,
                  {
                    count: defaultCount(PostView.likeCount(post)),
                    isToggled: JsValue.isTruthy(viewerValue(post, PostView.like)),
                    hasBeenToggled: hasLikeIconBeenToggled,
                    renderCount: ({count}) =>
                      React.jsx(
                        PostControlButton.\"PostControlButtonText",
                        countTextProps(
                          ~testID="likeCount",
                          ~children=React.string(formatPostStatCount(count)),
                        ),
                      ),
                  },
                ),
              ]),
            ),
          ),
        )}
      </NativeView>
      <NativeView />
    </NativeView>
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.justifyEnd,
        secondaryControlSpacingStyles,
      ])}
    >
      {React.jsx(
        BookmarkButton.make,
        bookmarkProps(
          ~post,
          ~big,
          ~logContext,
          ~hitSlop={right: RescriptUi.gapValue(secondaryControlSpacingStyles) / 2.0},
        ),
      )}
      {React.jsx(
        shareMenuButton,
        {
          testID: "postShareBtn",
          post,
          big,
          record,
          richText,
          timestamp: PostView.indexedAt(post),
          threadgateRecord,
          postNumbering,
          onShare,
          hitSlop: {
            left: RescriptUi.gapValue(secondaryControlSpacingStyles) / 2.0,
            right: RescriptUi.gapValue(secondaryControlSpacingStyles) / 2.0,
          },
          logContext,
        },
      )}
      {React.jsx(
        postMenuButton,
        {
          testID: "postDropdownBtn",
          post,
          big,
          record,
          richText,
          timestamp: PostView.indexedAt(post),
          threadgateRecord,
          onShowLess,
          hitSlop: {left: RescriptUi.gapValue(secondaryControlSpacingStyles) / 2.0},
          logContext,
          forceGoogleTranslate,
        },
      )}
    </NativeView>
  </NativeView>
})

let \"PostControls" = React.memo(\"PostControls")
let make = \"PostControls"

type skeletonProps = {big?: bool, style?: Style.t, variant?: variant}
@get external skeletonBig: skeletonProps => Nullable.t<bool> = "big"
@get external skeletonStyle: skeletonProps => Style.t = "style"
@get external skeletonVariant: skeletonProps => Nullable.t<variant> = "variant"

let \"PostControlsSkeleton" = React.component((props: skeletonProps) => {
  let big = skeletonBig(props)
  let style = skeletonStyle(props)
  let variant = skeletonVariant(props)
  let {gtPhone} = RescriptUi.useBreakpoints()
  let rowHeight = JsValue.isTruthy(big) ? 32.0 : 28.0
  let padding = 4.0
  let size = rowHeight - padding * 2.0
  let secondaryControlSpacingStyles = useSecondaryControlSpacingStyles(variant, big, gtPhone)
  let itemStyles = Style.Object(dict{"padding": JsValue.toUnknown(padding)})
  <Skeleton.RowView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.justifyBetween,
      RescriptUi.alignCenter,
      RescriptUi.gapMd,
      style,
    ])}
  >
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.flex1,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(320.0)}),
      ])}
    >
      <NativeView
        style={Style.Array([
          itemStyles,
          RescriptUi.flex1,
          RescriptUi.alignStart,
          Style.Object(dict{"marginLeft": JsValue.toUnknown(-padding)}),
        ])}
      >
        <Skeleton.RoundedPill blend=true size />
      </NativeView>
      <NativeView style={Style.Array([itemStyles, RescriptUi.flex1, RescriptUi.alignStart])}>
        <Skeleton.RoundedPill blend=true size />
      </NativeView>
      <NativeView style={Style.Array([itemStyles, RescriptUi.flex1, RescriptUi.alignStart])}>
        <Skeleton.RoundedPill blend=true size />
      </NativeView>
    </NativeView>
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.justifyEnd,
        secondaryControlSpacingStyles,
      ])}
    >
      <NativeView style=itemStyles>
        <Skeleton.Round blend=true size />
      </NativeView>
      <NativeView style=itemStyles>
        <Skeleton.Round blend=true size />
      </NativeView>
      <NativeView style=itemStyles>
        <Skeleton.Round blend=true size />
      </NativeView>
    </NativeView>
  </Skeleton.RowView>
})
