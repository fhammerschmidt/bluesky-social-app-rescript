module Style = NativeStyle
module PostView = RescriptAtproto.PostView

type props = {
  post: RescriptAtproto.PostView.t,
  record: PostPresentationUi.postRecord,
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

module PostContent = {
  type props = {
    moderation: ProfileModeration.decision,
    richText: SdkRichText.t,
    postEmbed: unknown,
    postAuthor: ProfileModeration.view,
    onOpenEmbed: unit => unit,
    post: PostView.t,
    postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
    additionalPostAlerts: array<UseModerationCauseDescription.cause>,
    feedDescriptor: option<string>,
  }

  @react.componentWithProps
  let make = (
    {
      post,
      postNumbering,
      moderation,
      richText,
      postEmbed,
      postAuthor,
      onOpenEmbed,
      additionalPostAlerts,
      feedDescriptor,
    }: props,
  ) => {
    let (limitLines, setLimitLines) = ReactState.useLazyBoolState(() =>
      Helpers.countLines(Nullable.make(SdkRichText.text(richText))) >=
      PostPresentationUi.maxPostLines
    )
    let showPostNumber = ThreadItemPostNumber.useHasThreadItemPostNumber(postNumbering)
    let record = React.useMemo1(
      () =>
        LexiconBindings.matches(PostPresentationUi.postSchema, PostView.record(post))
          ? PostView.record(post)
          : JsValue.toUnknown(Nullable.undefined),
      [post],
    )
    let onPressShowMore = React.useCallback1(() => setLimitLines(false), [setLimitLines])
    let contentUi = ProfileModeration.ui(moderation, "contentList")
    let children = [
      React.jsx(
        PostPresentationUi.postAlerts,
        {
          post,
          modui: ProfileModeration.ui(moderation, "contentList"),
          style: Style.Array([RescriptUi.pbXs]),
          additionalCauses: additionalPostAlerts,
        },
      ),
      if JsValue.isTruthy(SdkRichText.text(richText)) {
        <NativeView style={Style.Array([PostPresentationUi.mb2xs])}>
          {React.jsx(
            PostPresentationUi.richText,
            {
              enableTags: true,
              testID: "postText",
              value: richText,
              numberOfLines: limitLines
                ? Nullable.make(Int.toFloat(PostPresentationUi.maxPostLines))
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
                  PostPresentationUi.showMore,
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
        ? <Translated hideTranslateLink=true post />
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
              PostPresentationUi.embed,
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
      PostPresentationUi.contentHider,
      {
        testID: "contentHider-post",
        modui: contentUi,
        ignoreMute: true,
        childContainerStyle: styles.contentHiderChild,
        children,
      },
    )
  }

  let make = React.memo(make)
}

module FeedItemInner = {
  type props = {
    post: RescriptAtproto.PostView.t,
    record: PostPresentationUi.postRecord,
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

  @react.componentWithProps
  let make = (
    {
      post,
      record,
      postNumbering,
      reason,
      feedContext,
      reqId,
      richText,
      moderation,
      parentAuthor,
      showReplyTo,
      isThreadChild,
      isThreadLastChild,
      isThreadParent,
      hideTopBorder,
      isParentBlocked,
      isParentNotFound,
      rootPost,
      onShowLess,
    }: props,
  ) => {
    let analytics = PostUi.useAnalytics()
    let queryClient = ReactQuery.useQueryClient()
    let openComposer = PostPresentationUi.useOpenComposer().openComposer
    let palette = PostPresentationUi.usePalette(#default)
    let theme = RescriptUi.useTheme()
    let currentAccount = PostPresentationUi.useSession().currentAccount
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
    let sendInteraction = PostPresentationUi.rawSendInteraction(feedback)
    let feedSourceInfo = feedback.feedSourceInfo
    let feedDescriptor = feedback.feedDescriptor
    let send = event =>
      sendInteraction({
        item: Nullable.make(PostView.uriString(post)),
        event: Nullable.make(event),
        feedContext,
        reqId,
      })->ignore
    let metric = (event: MetricEvent.event<PostMetricPayloads.postWithPosition>) =>
      PostUi.metricEvent(
        analytics,
        event,
        {
          uri: PostView.uri(post),
          authorDid: ProfileModeration.did(PostModeration.author(post)),
          logContext: #FeedItem,
          ?feedDescriptor,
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
      metric(MetricEvent.postClickthroughAuthor)
    }
    let onOpenReposter = () => send("app.bsky.feed.defs#clickthroughReposter")
    let onOpenEmbed = () => {
      send("app.bsky.feed.defs#clickthroughEmbed")
      metric(MetricEvent.postClickthroughEmbed)
    }
    let onBeforePress = () => {
      send("app.bsky.feed.defs#clickthroughItem")
      metric(MetricEvent.postClickthroughItem)
      UnstableProfileCache.unstableCacheProfileView(
        queryClient,
        PostModeration.author(post),
      )->ignore
      PostPresentationUi.stashPostSource({
        feedSourceInfo,
        post: {
          post,
          reason: LexiconBindings.isType(PostPresentationUi.reasonRepostSchema, reason)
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
        PostPresentationUi.threadgateSchema,
        switch PostPresentationUi.threadgate(rootPost) {
        | Nullable.Value(view) => view.record
        | _ => JsValue.toUnknown(Nullable.undefined)
        },
      )
    ) {
      Nullable.make(
        PostPresentationUi.checkedThreadgateRecord(PostPresentationUi.threadgatePresent(rootPost)),
      )
    } else {
      Nullable.undefined
    }
    let live = LiveStatusTypes.isActive(
      LiveNowState.useActorStatus(Nullable.make(PostModeration.author(post))),
    )
    let threadgateHiddenReplies = ThreadgateHiddenReplies.useMergedThreadgateHiddenReplies({
      threadgateRecord: threadgateRecord,
    })
    let did = switch currentAccount {
    | Nullable.Value(account) => Nullable.make(account.did)
    | _ => Nullable.undefined
    }
    let additionalPostAlerts = React.useMemo3(() => {
      let isPostHiddenByThreadgate = threadgateHiddenReplies->Set.has(PostView.uri(post))
      let rootPostUri = if (
        LexiconBindings.isType(PostPresentationUi.postSchema, PostView.record(post))
      ) {
        let reply = switch PostPresentationUi.nullableRecord(post) {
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
            PostPresentationUi.replyHiddenCause(
              ~\"type"=#"reply-hidden",
              ~source={kind: #user, did},
              ~priority=6,
            ),
          ]
        : []
    }, (post, did, threadgateHiddenReplies))
    let replyLineColor = () =>
      PostPresentationUi.selectColor(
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
            React.jsx(PostPresentationUi.postReason, {reason, moderation, onOpenReposter})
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
          <PostPresentationUi.PreviewableUserAvatar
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
            PostPresentationUi.postMeta,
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
            ? React.jsx(
                PostPresentationUi.repliedTo,
                {parentAuthor, isParentBlocked, isParentNotFound},
              )
            : if !showReplyTo {
                ReactElements.falseNode
              } else {
                ReactElements.FalsyChild.make(JsValue.toUnknown(isParentNotFound))
              }}
          <PostContent
            moderation
            richText
            postEmbed={PostView.embed(post)}
            postAuthor={PostModeration.author(post)}
            onOpenEmbed
            post
            postNumbering
            additionalPostAlerts
            feedDescriptor
          />
          <PostControls
            post
            record
            richText
            onPressReply
            logContext=#FeedItem
            threadgateRecord=?{ReactElements.optionalNullProp(threadgateRecord)}
            postNumbering=?{ReactElements.optionalNullProp(postNumbering)}
            onShowLess=?{ReactElements.optionalNullProp(onShowLess)}
          />
          <KnownLikers
            post={PostPresentationUi.knownLikersPost(post)}
            feature={PostPresentationUi.knownLikersFeature}
            outerStyle={Style.Array([RescriptUi.pySm])}
          />
        </NativeView>
        <DiscoverDebug feedContext />
      </NativeView>
    React.jsx(
      ImageGallery.\"GalleryBleed",
      {
        children: <PostHoverLink
          kind={PostHoverLink.Feed({testID, feedContext})}
          style=outerStyles
          href
          onBeforePress
          children={[reasonRow, layout]}
        />,
      },
    )
  }

  let make = React.memo(make)
}

@react.componentWithProps
let make = (
  {
    post,
    record: recordProp,
    ?postNumbering,
    reason,
    feedContext,
    reqId,
    moderation,
    parentAuthor,
    showReplyTo,
    ?isThreadChild,
    ?isThreadLastChild,
    ?isThreadParent,
    ?hideTopBorder,
    ?isParentBlocked,
    ?isParentNotFound,
    rootPost,
    ?onShowLess,
  }: props,
) => {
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
    let child =
      <FeedItemInner
        post
        record
        postNumbering={Nullable.fromOption(postNumbering)}
        reason
        feedContext
        reqId
        richText
        parentAuthor
        showReplyTo
        moderation
        isThreadChild={Nullable.fromOption(isThreadChild)}
        isThreadLastChild={Nullable.fromOption(isThreadLastChild)}
        isThreadParent={Nullable.fromOption(isThreadParent)}
        hideTopBorder={Nullable.fromOption(hideTopBorder)}
        isParentBlocked={Nullable.fromOption(isParentBlocked)}
        isParentNotFound={Nullable.fromOption(isParentNotFound)}
        rootPost
        onShowLess={Nullable.fromOption(onShowLess)}
      />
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
}

let \"PostFeedItem" = make
