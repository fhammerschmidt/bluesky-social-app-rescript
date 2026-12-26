module Style = NativeStyle
module PostView = RescriptAtproto.PostView

type props = {
  post: RescriptAtproto.PostView.t,
  record: PostFeedItemUi.postRecord,
  postNumbering?: ThreadItemPostNumber.numbering,
  reason: Nullable.t<PostFeedReason.reason>,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
  moderation: ProfileModeration.decision,
  parentAuthor: Nullable.t<PostRepliedTo.profile>,
  showReplyTo: bool,
  isThreadChild?: bool,
  isThreadLastChild?: bool,
  isThreadParent?: bool,
  hideTopBorder?: bool,
  isParentBlocked?: bool,
  isParentNotFound?: bool,
  rootPost: RescriptAtproto.PostView.t,
  onShowLess?: FeedFeedbackQueue.interaction => unit,
}

// All optional properties may be forwarded as native undefined. This typed
// raw view does not change the supplied props object's identity or shape.
type rawProps = {
  post: RescriptAtproto.PostView.t,
  record: PostFeedItemUi.postRecord,
  postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
  reason: Nullable.t<PostFeedReason.reason>,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
  moderation: ProfileModeration.decision,
  parentAuthor: Nullable.t<PostRepliedTo.profile>,
  showReplyTo: bool,
  isThreadChild: Nullable.t<bool>,
  isThreadLastChild: Nullable.t<bool>,
  isThreadParent: Nullable.t<bool>,
  hideTopBorder: Nullable.t<bool>,
  isParentBlocked: Nullable.t<bool>,
  isParentNotFound: Nullable.t<bool>,
  rootPost: RescriptAtproto.PostView.t,
  onShowLess: Nullable.t<FeedFeedbackQueue.interaction => unit>,
}

external rawProps: props => rawProps = "%identity"

type innerProps = {
  post: RescriptAtproto.PostView.t,
  record: PostFeedItemUi.postRecord,
  postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
  reason: Nullable.t<PostFeedReason.reason>,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
  richText: SdkRichText.t,
  parentAuthor: Nullable.t<PostRepliedTo.profile>,
  showReplyTo: bool,
  moderation: ProfileModeration.decision,
  isThreadChild: Nullable.t<bool>,
  isThreadLastChild: Nullable.t<bool>,
  isThreadParent: Nullable.t<bool>,
  hideTopBorder: Nullable.t<bool>,
  isParentBlocked: Nullable.t<bool>,
  isParentNotFound: Nullable.t<bool>,
  rootPost: RescriptAtproto.PostView.t,
  onShowLess: Nullable.t<FeedFeedbackQueue.interaction => unit>,
}

type contentProps = {
  moderation: ProfileModeration.decision,
  richText: SdkRichText.t,
  postEmbed: unknown,
  postAuthor: ProfileModeration.view,
  onOpenEmbed: unit => unit,
  post: PostView.t,
  postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
  additionalPostAlerts: array<UseModerationCauseDescription.cause>,
  feedDescriptor: Nullable.t<string>,
}

type styles = {
  outer: Style.t,
  replyLine: Style.t,
  layout: Style.t,
  layoutAvi: Style.t,
  layoutContent: Style.t,
  alert: Style.t,
  contentHiderChild: Style.t,
  embed: Style.t,
  translateLink: Style.t,
}

let styles: styles = NativeApi.StyleSheet.create({
  outer: Style.Object(
    dict{
      "paddingLeft": JsValue.toUnknown(10),
      "paddingRight": JsValue.toUnknown(15),
      "cursor": JsValue.toUnknown("pointer"),
    },
  ),
  replyLine: Style.Object(
    dict{
      "flexGrow": JsValue.toUnknown(1),
      "width": JsValue.toUnknown(2),
      "marginLeft": JsValue.toUnknown("auto"),
      "marginRight": JsValue.toUnknown("auto"),
    },
  ),
  layout: Style.Object(
    dict{"flexDirection": JsValue.toUnknown("row"), "marginTop": JsValue.toUnknown(1)},
  ),
  layoutAvi: Style.Object(
    dict{"paddingLeft": JsValue.toUnknown(8), "paddingRight": JsValue.toUnknown(10)},
  ),
  layoutContent: Style.Object(dict{"flex": JsValue.toUnknown(1)}),
  alert: Style.Object(
    dict{"marginTop": JsValue.toUnknown(6), "marginBottom": JsValue.toUnknown(6)},
  ),
  contentHiderChild: Style.Object(dict{"marginTop": JsValue.toUnknown(6)}),
  embed: Style.Object(dict{"marginBottom": JsValue.toUnknown(6)}),
  translateLink: Style.Object(dict{"marginBottom": JsValue.toUnknown(6)}),
})

let \"PostContent" = React.memo(
  React.component((props: contentProps) => {
    let post = props.post
    let postNumbering = props.postNumbering
    let moderation = props.moderation
    let richText = props.richText
    let postEmbed = props.postEmbed
    let postAuthor = props.postAuthor
    let onOpenEmbed = props.onOpenEmbed
    let additionalPostAlerts = props.additionalPostAlerts
    let feedDescriptor = props.feedDescriptor
    let (limitLines, setLimitLines) = ReactState.useLazyBoolState(() =>
      Helpers.countLines(Nullable.make(SdkRichText.text(richText))) >= PostFeedItemUi.maxPostLines
    )
    let showPostNumber = ThreadItemPostNumber.useHasThreadItemPostNumber(postNumbering)
    let record = React.useMemo1(
      () =>
        LexiconBindings.matches(PostFeedItemUi.postSchema, PostView.record(post))
          ? PostView.record(post)
          : JsValue.toUnknown(Nullable.undefined),
      [post],
    )
    let onPressShowMore = React.useCallback1(() => setLimitLines(false), [setLimitLines])
    let contentUi = ProfileModeration.ui(moderation, "contentList")
    let children = [
      React.jsx(
        PostFeedItemUi.postAlerts,
        {
          post,
          modui: ProfileModeration.ui(moderation, "contentList"),
          style: Style.Array([RescriptUi.pbXs]),
          additionalCauses: additionalPostAlerts,
        },
      ),
      if JsValue.isTruthy(SdkRichText.text(richText)) {
        <NativeView style={Style.Array([PostFeedItemUi.mb2xs])}>
          {React.jsx(
            PostFeedItemUi.richText,
            {
              enableTags: true,
              testID: "postText",
              value: richText,
              numberOfLines: limitLines
                ? Nullable.make(Int.toFloat(PostFeedItemUi.maxPostLines))
                : Nullable.undefined,
              style: Style.Array([RescriptUi.flex1, RescriptUi.textMd]),
              authorHandle: ProfileModeration.handle(postAuthor),
              shouldProxyLinks: true,
              suffixOffset: ThreadItemPostNumber.\"POST_NUMBER_INLINE_OFFSET",
              suffix: !limitLines && showPostNumber
                ? <ThreadItemPostNumber value=postNumbering />
                : ReactElements.undefined,
            },
          )}
          {limitLines
            ? <NativeView
                style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
              >
                {React.jsx(
                  PostFeedItemUi.showMore,
                  {style: Style.Array([RescriptUi.textMd]), onPress: onPressShowMore},
                )}
                <ThreadItemPostNumber inline=false value=postNumbering />
              </NativeView>
            : ReactElements.falseNode}
        </NativeView>
      } else {
        <ThreadItemPostNumber inline=false value=postNumbering />
      },
      JsValue.isTruthy(record)
        ? <PostFeedItemUi.TranslatedPost hideTranslateLink=true post />
        : ReactElements.FalsyChild.make(record),
      JsValue.isTruthy(postEmbed)
        ? <NativeView
            style={Style.Array([
              RescriptUi.pbXs,
              MaybeApplyGalleryOffsetStyles.maybeApplyGalleryOffsetStyles(
                #embed,
                {
                  post,
                  modui: ProfileModeration.ui(moderation, "contentList"),
                  additionalCauses: additionalPostAlerts,
                },
              ),
            ])}
          >
            {React.jsx(
              PostFeedItemUi.embed,
              {
                embed: postEmbed,
                moderation,
                onOpen: onOpenEmbed,
                viewContext: #Feed,
                post,
                feedDescriptor,
              },
            )}
          </NativeView>
        : React.null,
    ]
    React.jsxs(
      PostFeedItemUi.contentHider,
      {
        testID: "contentHider-post",
        modui: contentUi,
        ignoreMute: true,
        childContainerStyle: styles.contentHiderChild,
        children,
      },
    )
  }),
)

// Hover affects only the link chrome, not the post's expensive content.
// The original React Compiler avoids rerendering that content on hover.
type hoverLinkProps = {
  testID: string,
  style: Style.t,
  href: string,
  onBeforePress: unit => unit,
  feedContext: Nullable.t<string>,
  reasonRow: React.element,
  layout: React.element,
  ref?: ReactRef.t<NativeView.node>,
}

@get external hoverRef: hoverLinkProps => ReactRef.t<NativeView.node> = "ref"

// The lowered JSX ref-forwarding call is deliberately outside React's compiler;
// preserve the original stable pointer callbacks and forward Bleed's exact ref.
let \"FeedItemHoverLink" = React.component(@directive("'use no memo'") (props: hoverLinkProps) => {
  let (hover, setHover) = ReactState.useBoolState(false)
  let onPointerEnter = React.useCallback1(() => setHover(true), [setHover])
  let onPointerLeave = React.useCallback1(() => setHover(false), [setHover])
  React.jsxs(
    PostFeedItemUi.Link.make,
    {
      testID: props.testID,
      style: props.style,
      href: props.href,
      noFeedback: true,
      accessible: false,
      onBeforePress: props.onBeforePress,
      dataSet: {feedContext: props.feedContext},
      onPointerEnter,
      onPointerLeave,
      children: [<SubtleHover hover />, props.reasonRow, props.layout],
      ref: hoverRef(props),
    },
  )
})

let \"FeedItemInner" = React.memo(
  React.component((props: innerProps) => {
    let post = props.post
    let record = props.record
    let postNumbering = props.postNumbering
    let reason = props.reason
    let feedContext = props.feedContext
    let reqId = props.reqId
    let richText = props.richText
    let moderation = props.moderation
    let parentAuthor = props.parentAuthor
    let showReplyTo = props.showReplyTo
    let isThreadChild = props.isThreadChild
    let isThreadLastChild = props.isThreadLastChild
    let isThreadParent = props.isThreadParent
    let hideTopBorder = props.hideTopBorder
    let isParentBlocked = props.isParentBlocked
    let isParentNotFound = props.isParentNotFound
    let rootPost = props.rootPost
    let onShowLess = props.onShowLess
    let analytics = PostUi.useAnalytics()
    let queryClient = ReactQuery.useQueryClient()
    let openComposer = PostFeedItemUi.useOpenComposer().openComposer
    let palette = PostFeedItemUi.usePalette(#default)
    let theme = RescriptUi.useTheme()
    let currentAccount = PostFeedItemUi.useSession().currentAccount
    let href = React.useMemo2(() => {
      let uri = RescriptAtproto.AtUri.make(PostView.uri(post))
      let href = PostUi.makeProfileLink(
        PostModeration.author(post),
        ["post", RescriptAtproto.AtUri.rkey(uri)],
      )
      let _rkey = RescriptAtproto.AtUri.rkey(uri)
      href
    }, (PostView.uri(post), PostModeration.author(post)))
    let feedback = FeedFeedback.useFeedFeedbackContext()
    let sendInteraction = PostFeedItemUi.rawSendInteraction(feedback)
    let feedSourceInfo = feedback.feedSourceInfo
    let feedDescriptor = feedback.feedDescriptor
    let send = event =>
      sendInteraction({
        item: Nullable.make(PostView.uriString(post)),
        event: Nullable.make(event),
        feedContext,
        reqId,
      })->ignore
    let metric = event =>
      PostFeedItemUi.metric(
        analytics,
        event,
        {
          uri: PostView.uri(post),
          authorDid: ProfileModeration.did(PostModeration.author(post)),
          logContext: #FeedItem,
          feedDescriptor,
        },
      )->ignore
    let onPressReply = () => {
      send("app.bsky.feed.defs#interactionReply")
      openComposer({
        replyTo: {
          uri: PostView.uri(post),
          cid: PostView.cid(post),
          text: {
            let text = record.text
            JsValue.isTruthy(text) ? text : ""
          },
          author: PostModeration.author(post),
          embed: PostView.embed(post),
          moderation,
          langs: record.langs,
        },
        logContext: #PostReply,
      })->ignore
    }
    let onOpenAuthor = () => {
      send("app.bsky.feed.defs#clickthroughAuthor")
      metric("post:clickthroughAuthor")
    }
    let onOpenReposter = () => send("app.bsky.feed.defs#clickthroughReposter")
    let onOpenEmbed = () => {
      send("app.bsky.feed.defs#clickthroughEmbed")
      metric("post:clickthroughEmbed")
    }
    let onBeforePress = () => {
      send("app.bsky.feed.defs#clickthroughItem")
      metric("post:clickthroughItem")
      PostFeedItemUi.unstableCacheProfileView(queryClient, PostModeration.author(post))->ignore
      PostFeedItemUi.stashPostSource({
        feedSourceInfo,
        post: {
          post,
          reason: LexiconBindings.isType(PostFeedItemUi.reasonRepostSchema, reason)
            ? JsValue.toUnknown(reason)
            : JsValue.toUnknown(Nullable.undefined),
          feedContext,
          reqId,
        },
      })
    }
    let outerStyles = Style.Array([
      styles.outer,
      Style.Object(
        dict{
          "borderColor": JsValue.toUnknown(palette.colors.border),
          "paddingBottom": JsValue.isTruthy(isThreadLastChild) ||
          (!JsValue.isTruthy(isThreadChild) && !JsValue.isTruthy(isThreadParent))
            ? JsValue.toUnknown(8)
            : JsValue.toUnknown(Nullable.undefined),
          "borderTopWidth": JsValue.toUnknown(
            JsValue.isTruthy(hideTopBorder) || JsValue.isTruthy(isThreadChild)
              ? 0.0
              : NativeApi.StyleSheet.value.hairlineWidth,
          ),
        },
      ),
    ])
    let threadgateRecord = if (
      LexiconBindings.isType(
        PostFeedItemUi.threadgateSchema,
        switch PostFeedItemUi.threadgate(rootPost) {
        | Nullable.Value(view) => view.record
        | _ => JsValue.toUnknown(Nullable.undefined)
        },
      )
    ) {
      Nullable.make(
        PostFeedItemUi.checkedThreadgateRecord(PostFeedItemUi.threadgatePresent(rootPost)),
      )
    } else {
      Nullable.undefined
    }
    let live = LiveStatusTypes.isActive(PostFeedItemUi.useActorStatus(PostModeration.author(post)))
    let threadgateHiddenReplies = PostFeedItemUi.useMergedThreadgateHiddenReplies({
      threadgateRecord: threadgateRecord,
    })
    let did = switch currentAccount {
    | Nullable.Value(account) => Nullable.make(account.did)
    | _ => Nullable.undefined
    }
    let additionalPostAlerts = React.useMemo3(() => {
      let isPostHiddenByThreadgate = threadgateHiddenReplies->Set.has(PostView.uri(post))
      let rootPostUri = if (
        LexiconBindings.isType(PostFeedItemUi.postSchema, PostView.record(post))
      ) {
        let reply = switch PostFeedItemUi.nullableRecord(post) {
        | Nullable.Value(record) => record.reply
        | _ => Nullable.undefined
        }
        let root = switch reply {
        | Nullable.Value(reply) =>
          switch reply.root {
          | Nullable.Value(root) => Nullable.make(root.uri)
          | _ => Nullable.undefined
          }
        | _ => Nullable.undefined
        }
        JsValue.isTruthy(root) ? root : Nullable.make(PostView.uri(post))
      } else {
        Nullable.undefined
      }
      let controlled = switch rootPostUri {
      | Nullable.Value(uri) if JsValue.isTruthy(uri) =>
        Nullable.make(RescriptAtproto.AtUri.host(RescriptAtproto.AtUri.make(uri))) === did
      | _ => false
      }
      controlled && isPostHiddenByThreadgate
        ? [
            PostFeedItemUi.replyHiddenCause(
              ~\"type"=#"reply-hidden",
              ~source={kind: #user, did},
              ~priority=6,
            ),
          ]
        : []
    }, (post, did, threadgateHiddenReplies))
    let replyLineColor = () =>
      PostFeedItemUi.selectColor(
        RescriptUi.themeName(theme),
        {
          light: RescriptUi.contrast100(theme.palette),
          dim: RescriptUi.contrast200(theme.palette),
          dark: RescriptUi.contrast200(theme.palette),
        },
      )
    let testID = `feedItem-by-${ProfileModeration.handle(PostModeration.author(post))}`
    let reasonRow =
      <NativeView
        style={Style.Object(
          dict{
            "flexDirection": JsValue.toUnknown("row"),
            "gap": JsValue.toUnknown(10),
            "paddingLeft": JsValue.toUnknown(8),
          },
        )}
      >
        <NativeView style={Style.Object(dict{"width": JsValue.toUnknown(42)})}>
          {JsValue.isTruthy(isThreadChild)
            ? <NativeView
                style={Style.Array([
                  styles.replyLine,
                  Style.Object(
                    dict{
                      "backgroundColor": JsValue.toUnknown(replyLineColor()),
                      "marginBottom": JsValue.toUnknown(4),
                    },
                  ),
                ])}
              />
            : ReactElements.FalsyChild.make(JsValue.toUnknown(isThreadChild))}
        </NativeView>
        <NativeView style={Style.Array([RescriptUi.ptSm, RescriptUi.flexShrink])}>
          {switch reason {
          | Nullable.Value(reason) if JsValue.isTruthy(reason) =>
            React.jsx(PostFeedItemUi.postReason, {reason, moderation, onOpenReposter})
          | _ => ReactElements.FalsyChild.make(JsValue.toUnknown(reason))
          }}
        </NativeView>
      </NativeView>
    let showParent =
      JsValue.isTruthy(parentAuthor) ||
      JsValue.isTruthy(isParentBlocked) ||
      JsValue.isTruthy(isParentNotFound)
    let layout =
      <NativeView style={styles.layout}>
        <NativeView style={styles.layoutAvi}>
          <PostFeedItemUi.PreviewableUserAvatar
            size=42.0
            profile={PostModeration.author(post)}
            moderation={ProfileModeration.ui(moderation, "avatar")}
            kind={PostUi.avatarKind(PostModeration.author(post))}
            onBeforePress=onOpenAuthor
            live
          />
          {JsValue.isTruthy(isThreadParent)
            ? <NativeView
                style={Style.Array([
                  styles.replyLine,
                  Style.Object(
                    dict{
                      "backgroundColor": JsValue.toUnknown(replyLineColor()),
                      "marginTop": JsValue.toUnknown(live ? 8 : 4),
                    },
                  ),
                ])}
              />
            : ReactElements.FalsyChild.make(JsValue.toUnknown(isThreadParent))}
        </NativeView>
        <NativeView
          style={Style.Array([
            styles.layoutContent,
            MaybeApplyGalleryOffsetStyles.maybeApplyGalleryOffsetStyles(
              #meta,
              {
                post,
                modui: ProfileModeration.ui(moderation, "contentList"),
                additionalCauses: additionalPostAlerts,
              },
            ),
          ])}
        >
          {React.jsx(
            PostFeedItemUi.postMeta,
            {
              author: PostModeration.author(post),
              moderation,
              timestamp: PostView.indexedAt(post),
              editedAt: PostView.editedAt(post),
              topic: switch record.topic {
              | Nullable.Value(topic) => Nullable.make(topic.value)
              | _ => Nullable.undefined
              },
              postHref: href,
              postUri: PostView.uri(post),
              onOpenAuthor,
            },
          )}
          {showReplyTo && showParent
            ? React.jsx(PostFeedItemUi.repliedTo, {parentAuthor, isParentBlocked, isParentNotFound})
            : if !showReplyTo {
                ReactElements.falseNode
              } else {
                ReactElements.FalsyChild.make(JsValue.toUnknown(isParentNotFound))
              }}
          {React.jsx(
            \"PostContent",
            {
              moderation,
              richText,
              postEmbed: PostView.embed(post),
              postAuthor: PostModeration.author(post),
              onOpenEmbed,
              post,
              postNumbering,
              additionalPostAlerts,
              feedDescriptor,
            },
          )}
          <PostFeedItemUi.PostControls
            post
            record
            richText
            onPressReply
            logContext=#FeedItem
            threadgateRecord
            postNumbering
            onShowLess
          />
          <KnownLikers
            post={PostFeedItemUi.knownLikersPost(post)}
            feature={PostFeedItemUi.knownLikersFeature}
            outerStyle={Style.Array([RescriptUi.pySm])}
          />
        </NativeView>
        <PostFeedItemUi.DiscoverDebug feedContext />
      </NativeView>
    React.jsx(
      ImageGallery.\"GalleryBleed",
      {
        children: React.jsx(
          \"FeedItemHoverLink",
          {testID, style: outerStyles, href, onBeforePress, feedContext, reasonRow, layout},
        ),
      },
    )
  }),
)

let \"PostFeedItem" = React.component((props: props) => {
  let props = rawProps(props)
  let post = props.post
  let recordProp = props.record
  let postNumbering = props.postNumbering
  let reason = props.reason
  let feedContext = props.feedContext
  let reqId = props.reqId
  let moderation = props.moderation
  let parentAuthor = props.parentAuthor
  let showReplyTo = props.showReplyTo
  let isThreadChild = props.isThreadChild
  let isThreadLastChild = props.isThreadLastChild
  let isThreadParent = props.isThreadParent
  let hideTopBorder = props.hideTopBorder
  let isParentBlocked = props.isParentBlocked
  let isParentNotFound = props.isParentNotFound
  let rootPost = props.rootPost
  let onShowLess = props.onShowLess
  let shadowed = PostShadow.usePostShadow(post)
  let record = switch shadowed {
  | PostShadow.Tombstone(_) => recordProp
  | Post(shadowed) => PostShadow.getShadowedPostRecord(shadowed, recordProp)
  }
  let richText = React.useMemo1(
    () => SdkRichText.make({text: record.text, facets: record.facets}),
    [record],
  )
  switch shadowed {
  | PostShadow.Tombstone(_) => React.null
  | Post(shadowed) if JsValue.isTruthy(richText) && JsValue.isTruthy(moderation) =>
    let post = PostShadow.asPostView(shadowed)
    let item: FeedFeedback.feedItem = {
      uri: Nullable.make(PostView.uriString(post)),
      authorDid: ProfileModeration.did(PostModeration.author(post)),
      feedContext,
      reqId,
      via: FeedFeedback.repostVia(JsValue.toUnknown(reason))->Nullable.fromOption,
    }
    let child = React.jsx(
      \"FeedItemInner",
      {
        post,
        record,
        postNumbering,
        reason,
        feedContext,
        reqId,
        richText,
        parentAuthor,
        showReplyTo,
        moderation,
        isThreadChild,
        isThreadLastChild,
        isThreadParent,
        hideTopBorder,
        isParentBlocked,
        isParentNotFound,
        rootPost,
        onShowLess,
      },
    )
    React.jsxKeyed(
      ReportDialogMetadataContext.\"Provider",
      {
        children: Some(
          React.jsx(
            FeedFeedback.\"FeedItemProvider",
            {value: Nullable.make(item), children: child},
          ),
        ),
      },
      ~key=PostView.uri(post),
      (),
    )
  | _ => React.null
  }
})

let make = \"PostFeedItem"
