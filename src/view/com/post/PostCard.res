module Style = NativeStyle
module PostView = RescriptAtproto.PostView

type props = {
  post: PostView.t,
  showReplyLine?: bool,
  hideTopBorder?: bool,
  hideTopic?: bool,
  style?: Style.t,
  onBeforePress?: unit => unit,
}

type rawProps = {
  post: PostView.t,
  showReplyLine: Nullable.t<bool>,
  hideTopBorder: Nullable.t<bool>,
  hideTopic: Nullable.t<bool>,
  style: Style.t,
  onBeforePress: Nullable.t<unit => unknown>,
}

external rawProps: props => rawProps = "%identity"

type innerProps = {
  post: PostView.t,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  moderation: ProfileModeration.decision,
  showReplyLine: Nullable.t<bool>,
  hideTopBorder: Nullable.t<bool>,
  hideTopic: Nullable.t<bool>,
  style: Style.t,
  onBeforePress: Nullable.t<unit => unknown>,
}

let postLeftPadding = 10
let avatarLeftPadding = 8
let \"POST_AVATAR_INSET" = postLeftPadding + avatarLeftPadding

type styles = {
  outer: Style.t,
  layout: Style.t,
  layoutAvi: Style.t,
  layoutContent: Style.t,
  alert: Style.t,
  replyLine: Style.t,
  contentHider: Style.t,
  contentHiderChild: Style.t,
}

let styles: styles = NativeApi.StyleSheet.create({
  outer: Style.Object(
    dict{
      "paddingTop": JsValue.toUnknown(10),
      "paddingRight": JsValue.toUnknown(15),
      "paddingBottom": JsValue.toUnknown(5),
      "paddingLeft": JsValue.toUnknown(postLeftPadding),
      "cursor": JsValue.toUnknown("pointer"),
    },
  ),
  layout: Style.Object(
    dict{"flexDirection": JsValue.toUnknown("row"), "gap": JsValue.toUnknown(10)},
  ),
  layoutAvi: Style.Object(dict{"paddingLeft": JsValue.toUnknown(avatarLeftPadding)}),
  layoutContent: Style.Object(dict{"flex": JsValue.toUnknown(1)}),
  alert: Style.Object(dict{"marginBottom": JsValue.toUnknown(6)}),
  replyLine: Style.Object(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "left": JsValue.toUnknown(36),
      "top": JsValue.toUnknown(70),
      "bottom": JsValue.toUnknown(0),
      "borderLeftWidth": JsValue.toUnknown(2),
    },
  ),
  contentHider: Style.Object(dict{"marginBottom": JsValue.toUnknown(2)}),
  contentHiderChild: Style.Object(dict{"marginTop": JsValue.toUnknown(6)}),
})

let \"PostInner" = React.component((props: innerProps) => {
  let post = props.post
  let record = props.record
  let richText = props.richText
  let moderation = props.moderation
  let showReplyLine = props.showReplyLine
  let hideTopBorder = props.hideTopBorder
  let hideTopic = props.hideTopic
  let style = props.style
  let outerOnBeforePress = props.onBeforePress
  let queryClient = ReactQuery.useQueryClient()
  let theme = RescriptUi.useTheme()
  let openComposer = PostPresentationUi.useOpenComposer().openComposer
  let (limitLines, setLimitLines) = ReactState.useLazyBoolState(() =>
    Helpers.countLines(Nullable.make(SdkRichText.text(richText))) >= PostPresentationUi.maxPostLines
  )
  let uri = RescriptAtproto.AtUri.make(PostView.uri(post))
  let href = PostUi.makeProfileLink(
    PostModeration.author(post),
    ["post", RescriptAtproto.AtUri.rkey(uri)],
  )
  let replyAuthorDid = if JsValue.isTruthy(record.reply) {
    let parentUri = switch PostPresentationUi.presentReply(record).parent {
    | Nullable.Value(parent) => Nullable.make(parent.uri)
    | _ => Nullable.undefined
    }
    let replyUri = switch parentUri {
    | Nullable.Value(uri) if JsValue.isTruthy(uri) => uri
    | _ => PostPresentationUi.presentRoot(PostPresentationUi.presentReply(record)).uri
    }
    RescriptAtproto.AtUri.hostname(RescriptAtproto.AtUri.make(replyUri))
  } else {
    ""
  }
  let onPressReply = React.useCallback4(() =>
    openComposer({
      replyTo: {
        uri: PostView.uri(post),
        cid: PostView.cid(post),
        text: record.text,
        author: PostModeration.author(post),
        embed: PostView.embed(post),
        moderation,
        langs: record.langs,
      },
      logContext: #PostReply,
    })->ignore
  , (openComposer, post, record, moderation))
  let onPressShowMore = React.useCallback1(() => setLimitLines(false), [setLimitLines])
  let onBeforePress = React.useCallback3(() => {
    PostPresentationUi.unstableCacheProfileView(queryClient, PostModeration.author(post))->ignore
    switch outerOnBeforePress {
    | Nullable.Value(callback) => callback()->ignore
    | _ => ()
    }
  }, (queryClient, PostModeration.author(post), outerOnBeforePress))
  let outerStyles = Style.Array([
    styles.outer,
    Style.Object(theme.atoms.border_contrast_low),
    JsValue.isTruthy(hideTopBorder) ? Style.False : RescriptUi.borderT,
    style,
  ])
  let replyLine = JsValue.isTruthy(showReplyLine)
    ? <NativeView
        style={Style.Array([
          styles.replyLine,
          Style.Object(
            dict{
              "backgroundColor": JsValue.toUnknown(
                PostPresentationUi.selectColor(
                  RescriptUi.themeName(theme),
                  {
                    light: RescriptUi.contrast100(theme.palette),
                    dim: RescriptUi.contrast200(theme.palette),
                    dark: RescriptUi.contrast200(theme.palette),
                  },
                ),
              ),
            },
          ),
        ])}
      />
    : ReactElements.FalsyChild.make(JsValue.toUnknown(showReplyLine))
  let layout =
    <NativeView style={styles.layout}>
      <NativeView style={styles.layoutAvi}>
        {React.jsx(
          PostPresentationUi.standaloneAvatar,
          {
            size: 42.0,
            profile: PostModeration.author(post),
            moderation: ProfileModeration.ui(moderation, "avatar"),
            kind: PostUi.avatarKind(PostModeration.author(post)),
          },
        )}
      </NativeView>
      <NativeView
        style={Style.Array([
          styles.layoutContent,
          MaybeApplyGalleryOffsetStyles.maybeApplyGalleryOffsetStyles(
            #meta,
            {post, modui: ProfileModeration.ui(moderation, "contentList"), additionalCauses: []},
          ),
        ])}
      >
        {React.jsx(
          PostPresentationUi.standaloneMeta,
          {
            author: PostModeration.author(post),
            moderation,
            timestamp: PostView.indexedAt(post),
            editedAt: PostView.editedAt(post),
            topic: JsValue.isTruthy(hideTopic)
              ? Nullable.undefined
              : switch record.topic {
                | Nullable.Value(topic) => Nullable.make(topic.value)
                | _ => Nullable.undefined
                },
            postHref: href,
            postUri: PostView.uri(post),
          },
        )}
        {replyAuthorDid != ""
          ? React.jsx(PostPresentationUi.replyAuthor, {parentAuthor: replyAuthorDid})
          : ReactElements.falseNode}
        {
          let contentUi = ProfileModeration.ui(moderation, "contentView")
          let children = [
            React.jsx(
              PostPresentationUi.standaloneAlerts,
              {
                post,
                modui: ProfileModeration.ui(moderation, "contentView"),
                style: Style.Array([RescriptUi.pbXs]),
              },
            ),
            JsValue.isTruthy(SdkRichText.text(richText))
              ? <NativeView style={Style.Array([PostPresentationUi.mb2xs])}>
                  {React.jsx(
                    PostPresentationUi.standaloneRich,
                    {
                      enableTags: true,
                      testID: "postText",
                      value: richText,
                      numberOfLines: limitLines
                        ? Nullable.make(Int.toFloat(PostPresentationUi.maxPostLines))
                        : Nullable.undefined,
                      style: Style.Array([RescriptUi.flex1, RescriptUi.textMd]),
                      authorHandle: ProfileModeration.handle(PostModeration.author(post)),
                      shouldProxyLinks: true,
                    },
                  )}
                  {limitLines
                    ? React.jsx(
                        PostPresentationUi.showMore,
                        {style: Style.Array([RescriptUi.textMd]), onPress: onPressShowMore},
                      )
                    : ReactElements.falseNode}
                </NativeView>
              : ReactElements.undefined,
            <PostPresentationUi.TranslatedPost hideTranslateLink=true post />,
            JsValue.isTruthy(PostView.embed(post))
              ? <NativeView
                  style={MaybeApplyGalleryOffsetStyles.maybeApplyGalleryOffsetStyles(
                    #embed,
                    {
                      post,
                      modui: ProfileModeration.ui(moderation, "contentList"),
                      additionalCauses: [],
                    },
                  )}
                >
                  {React.jsx(
                    PostPresentationUi.standaloneEmbed,
                    {embed: PostView.embed(post), moderation, viewContext: #Feed, post},
                  )}
                </NativeView>
              : React.null,
          ]
          React.jsxs(
            PostPresentationUi.standaloneHider,
            {
              modui: contentUi,
              style: styles.contentHider,
              childContainerStyle: styles.contentHiderChild,
              children,
            },
          )
        }
        {React.jsx(
          PostPresentationUi.standaloneControls,
          {post, record, richText, onPressReply, logContext: #Post},
        )}
      </NativeView>
    </NativeView>
  React.jsx(
    ImageGallery.\"GalleryBleed",
    {
      children: React.jsx(
        PostHoverLink.make,
        {kind: Standalone, style: outerStyles, href, onBeforePress, children: [replyLine, layout]},
      ),
    },
  )
})

let \"Post" = React.component((props: props) => {
  let props = rawProps(props)
  let post = props.post
  let showReplyLine = props.showReplyLine
  let hideTopBorder = props.hideTopBorder
  let hideTopic = switch props.hideTopic {
  | Nullable.Undefined => Nullable.make(false)
  | value => value
  }
  let style = props.style
  let onBeforePress = props.onBeforePress
  let moderationOpts = PostUi.useModerationOpts()
  let shadowed = PostShadow.usePostShadow(post)
  let record = React.useMemo2(() =>
    if !LexiconBindings.matches(PostPresentationUi.postSchema, PostView.record(post)) {
      Nullable.undefined
    } else {
      switch shadowed {
      | PostShadow.Tombstone(_) => Nullable.make(PostPresentationUi.checkedRecord(post))
      | Post(shadowed) =>
        Nullable.make(
          PostShadow.getShadowedPostRecord(shadowed, PostPresentationUi.checkedRecord(post)),
        )
      }
    }
  , (post, shadowed))
  let richText = React.useMemo1(() =>
    switch record {
    | Nullable.Value(record) if JsValue.isTruthy(record) =>
      Nullable.make(SdkRichText.make({text: record.text, facets: record.facets}))
    | _ => Nullable.undefined
    }
  , [record])
  let moderation = React.useMemo2(() =>
    switch moderationOpts {
    | Nullable.Value(opts) if JsValue.isTruthy(opts) =>
      Nullable.make(PostModeration.moderatePost(post, opts))
    | _ => Nullable.undefined
    }
  , (moderationOpts, post))
  switch (shadowed, record, richText, moderation) {
  | (
      PostShadow.Post(shadowed),
      Nullable.Value(record),
      Nullable.Value(richText),
      Nullable.Value(moderation),
    ) if JsValue.isTruthy(record) && JsValue.isTruthy(richText) && JsValue.isTruthy(moderation) =>
    let post = PostShadow.asPostView(shadowed)
    React.jsxKeyed(
      ReportDialogMetadataContext.\"Provider",
      {
        children: Some(
          React.jsx(
            \"PostInner",
            {
              post,
              record,
              richText,
              moderation,
              showReplyLine,
              hideTopBorder,
              hideTopic,
              style,
              onBeforePress,
            },
          ),
        ),
      },
      ~key=PostView.uri(post),
      (),
    )
  | _ => React.null
  }
})

let make = \"Post"
