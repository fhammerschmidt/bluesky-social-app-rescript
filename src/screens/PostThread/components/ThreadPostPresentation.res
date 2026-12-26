module PostView = RescriptAtproto.PostView

type numbering = ThreadItemPostNumber.numbering

type value = {
  post: PostView.t,
  opThreadPostIndex?: float,
  opThreadPostCount?: float,
}

type ui = {
  showParentReplyLine: bool,
  showChildReplyLine: bool,
  precedesChildReadMore: bool,
  indent: float,
  isLastChild: bool,
  skippedIndentIndices: Set.t<float>,
}

type item = {value: value, moderation: ProfileModeration.decision, ui: ui}
type overrides = {moderation?: bool, topBorder?: bool}
type postedThreadItem = ThreadQueryModel.apiItem
type successData = {replyToUri?: string, posts: array<postedThreadItem>}
type onPostSuccess = option<successData> => unit

type props = {
  item: item,
  overrides?: overrides,
  onPostSuccess?: onPostSuccess,
  threadgateRecord?: PostPresentationUi.threadgateRecord,
}

@get external itemValue: item => value = "value"
@get external rawOverrides: props => Nullable.t<overrides> = "overrides"
@get external rawOnPostSuccess: props => Nullable.t<onPostSuccess> = "onPostSuccess"

@get
external rawThreadgateRecord: props => Nullable.t<PostPresentationUi.threadgateRecord> =
  "threadgateRecord"

@get external overrideModeration: overrides => Nullable.t<bool> = "moderation"
@get external overrideTopBorder: overrides => Nullable.t<bool> = "topBorder"

let moderationDisabled = overrides =>
  switch overrides {
  | Nullable.Value(overrides) => overrideModeration(overrides) === Nullable.make(true)
  | _ => false
  }

let topBorderDisabled = overrides =>
  switch overrides {
  | Nullable.Value(overrides) => overrideTopBorder(overrides) === Nullable.make(true)
  | _ => false
  }

type replyParams = {
  replyTo: PostPresentationUi.replyTo,
  onPostSuccess: Nullable.t<onPostSuccess>,
  logContext: [#PostReply],
}

type composer = {openComposer: replyParams => unknown}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

@get external composerValue: composer => replyParams => unknown = "openComposer"

type presentation = {
  post: PostView.t,
  shadowView: PostView.t,
  record: PostPresentationUi.postRecord,
  numbering: Nullable.t<numbering>,
  moderation: ProfileModeration.decision,
  richText: SdkRichText.t,
  limitLines: bool,
  showPostNumber: bool,
  postHref: string,
  additionalPostAlerts: array<UseModerationCauseDescription.cause>,
  onPressReply: unit => unit,
  onPressShowMore: unit => unit,
}

let rootUri = (record: PostPresentationUi.postRecord, post) => {
  let uri = switch record.reply {
  | Nullable.Value(reply) =>
    switch reply.root {
    | Nullable.Value(root) => Nullable.make(root.uri)
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }
  switch uri {
  | Nullable.Value(uri) if JsValue.isTruthy(uri) => uri
  | _ => PostView.uri(post)
  }
}

@get external accountDid: PostPresentationUi.account => string = "did"

// The original production compiler caches these by primitive data and set
// identity, not by the enclosing account or shadow objects.
let useAdditionalAlerts =
  @directive("'use no memo'") (postUri, did, threadRootUri, threadgateHiddenReplies) =>
    React.useMemo4(() => {
      let isHidden = threadgateHiddenReplies->Set.has(postUri)
      let isControlled =
        Nullable.make(RescriptAtproto.AtUri.host(RescriptAtproto.AtUri.make(threadRootUri))) === did
      isControlled && isHidden
        ? [
            PostPresentationUi.replyHiddenCause(
              ~\"type"=#"reply-hidden",
              ~source={kind: #user, did},
              ~priority=6,
            ),
          ]
        : []
    }, (postUri, did, threadgateHiddenReplies, threadRootUri))

let useReplyAction =
  @directive("'use no memo'") (
    openComposer,
    post,
    shadowView,
    record: PostPresentationUi.postRecord,
    onPostSuccess,
    moderation,
  ) => ReactState.useCallback9(() => {
      openComposer({
        replyTo: {
          uri: PostView.uri(post),
          cid: PostView.cid(shadowView),
          text: record.text,
          author: PostModeration.author(post),
          embed: PostView.embed(shadowView),
          moderation,
          langs: record.langs,
        },
        onPostSuccess,
        logContext: #PostReply,
      })->ignore
    }, (
      moderation,
      onPostSuccess,
      openComposer,
      PostModeration.author(post),
      PostView.uri(post),
      PostView.cid(shadowView),
      PostView.embed(shadowView),
      record.langs,
      record.text,
    ))

let usePresentation = (item: item, postShadow, threadgateRecord, onPostSuccess) => {
  let openComposer = composerValue(useOpenComposer())
  let {currentAccount} = PostPresentationUi.useSession()
  let post = itemValue(item).post
  let record = PostShadow.getShadowedPostRecord(
    postShadow,
    PostPresentationUi.checkedRecord(itemValue(item).post),
  )
  let numbering = Nullable.make(itemValue(item) :> numbering)
  let showPostNumber = ThreadItemPostNumber.useHasThreadItemPostNumber(numbering)
  let moderation = item.moderation
  let richText = React.useMemo1(
    () => SdkRichText.make({text: record.text, facets: record.facets}),
    [record],
  )
  let limitState = ReactState.useLazyBoolState(() =>
    Helpers.countLines(Nullable.make(SdkRichText.text(richText))) >= PostPresentationUi.maxPostLines
  )
  let limitLines = JsArray.pairFirst(limitState)
  let setLimitLines = JsArray.pairSecond(limitState)
  let threadRootUri = rootUri(record, post)
  let postHref = React.useMemo2(() => {
    let uri = RescriptAtproto.AtUri.make(PostView.uri(post))
    PostUi.makeProfileLink(PostModeration.author(post), ["post", RescriptAtproto.AtUri.rkey(uri)])
  }, (PostView.uri(post), PostModeration.author(post)))
  let threadgateHiddenReplies = ThreadgateHiddenReplies.useMergedThreadgateHiddenReplies({
    threadgateRecord: threadgateRecord,
  })
  let did = switch currentAccount {
  | Nullable.Value(account) => Nullable.make(accountDid(account))
  | _ => Nullable.undefined
  }
  let additionalPostAlerts = useAdditionalAlerts(
    PostView.uri(post),
    did,
    threadRootUri,
    threadgateHiddenReplies,
  )
  let shadowView = PostShadow.asPostView(postShadow)
  let onPressReply = useReplyAction(
    openComposer,
    post,
    shadowView,
    record,
    onPostSuccess,
    moderation,
  )
  let onPressShowMore = React.useCallback1(() => setLimitLines(false), [setLimitLines])
  {
    post,
    shadowView,
    record,
    numbering,
    moderation,
    richText,
    limitLines,
    showPostNumber,
    postHref,
    additionalPostAlerts,
    onPressReply,
    onPressShowMore,
  }
}

@obj
external richProps: (
  ~enableTags: bool,
  ~value: SdkRichText.value,
  ~style: NativeStyle.t,
  ~numberOfLines: Nullable.t<float>,
  ~authorHandle: string,
  ~shouldProxyLinks: bool,
  ~suffixOffset: float,
  ~suffix: React.element,
) => RichText.props = ""

@obj
external metaProps: (
  ~author: ProfileModeration.view,
  ~moderation: ProfileModeration.decision,
  ~timestamp: string,
  ~editedAt: Nullable.t<string>,
  ~topic: Nullable.t<string>,
  ~postHref: string,
  ~postUri: string,
  ~style: NativeStyle.t,
) => PostMeta.props = ""

@obj
external embedProps: (
  ~embed: unknown,
  ~moderation: ProfileModeration.decision,
  ~viewContext: PostEmbed.viewContext,
  ~post: PostView.t,
) => PostEmbed.embedProps = ""

@obj
external controlProps: (
  ~post: PostView.t,
  ~record: PostPresentationUi.postRecord,
  ~richText: SdkRichText.t,
  ~onPressReply: unit => unit,
  ~logContext: PostControls.logContext,
  ~threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  ~postNumbering: Nullable.t<numbering>,
) => PostControls.props = ""

module Avatar = {
  type props = {
    size: float,
    profile: ProfileModeration.view,
    moderation: ProfileModeration.ui,
    @as("type") kind: [#labeler | #user],
    live: bool,
  }

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

module DebugFieldDisplay = {
  type props = {subject: PostView.t}

  @module("#/components/DebugFieldDisplay")
  external make: React.component<props> = "DebugFieldDisplay"
}

let avatarKind = profile =>
  switch ProfileModeration.associated(profile) {
  | Some(associated) if JsValue.isTruthy(associated.labeler) => #labeler
  | _ => #user
  }

let topic = (record: PostPresentationUi.postRecord) =>
  switch record.topic {
  | Nullable.Value(topic) => Nullable.make(topic.value)
  | _ => Nullable.undefined
  }

module Style = NativeStyle
type layout = Linear | Tree

@obj
external compactControlProps: (
  ~variant: PostControls.variant,
  ~post: PostView.t,
  ~record: PostPresentationUi.postRecord,
  ~richText: SdkRichText.t,
  ~onPressReply: unit => unit,
  ~logContext: PostControls.logContext,
  ~threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  ~postNumbering: Nullable.t<numbering>,
) => PostControls.props = ""

@obj
external treeMetaProps: (
  ~author: ProfileModeration.view,
  ~moderation: ProfileModeration.decision,
  ~timestamp: string,
  ~editedAt: Nullable.t<string>,
  ~topic: Nullable.t<string>,
  ~postHref: string,
  ~postUri: string,
  ~avatarSize: float,
  ~style: NativeStyle.t,
  ~showAvatar: bool,
) => PostMeta.props = ""

// Both original thread layouts independently cache these identical content
// leaves. Keep the two intentional rendering differences at the boundary.
let useContentNodes =
  @directive("'use no memo'") (layout, presentation: presentation, threadgateRecord) => {
    let {
      post,
      shadowView,
      record,
      numbering,
      moderation,
      richText,
      limitLines,
      showPostNumber,
      additionalPostAlerts,
      onPressReply,
      onPressShowMore,
    } = presentation
    let alertsModui = React.useMemo1(
      () => ProfileModeration.ui(moderation, "contentList"),
      [moderation],
    )
    let alerts = React.useMemo3(
      () =>
        <PostAlerts
          post
          modui=alertsModui
          style={Style.Array([RescriptUi.pb2xs])}
          additionalCauses=additionalPostAlerts
        />,
      (additionalPostAlerts, post, alertsModui),
    )
    let authorHandle = ProfileModeration.handle(PostModeration.author(post))
    let text = React.useMemo5(() =>
      JsValue.isTruthy(SdkRichText.text(richText))
        ? <NativeView style={Style.Array([PostPresentationUi.mb2xs])}>
            {React.jsx(
              RichText.make,
              richProps(
                ~enableTags=true,
                ~value=SdkRichText.valueOfRichText(richText),
                ~style=Style.Array([RescriptUi.flex1, RescriptUi.textMd]),
                ~numberOfLines=limitLines
                  ? Nullable.make(Int.toFloat(PostPresentationUi.maxPostLines))
                  : Nullable.undefined,
                ~authorHandle,
                ~shouldProxyLinks=true,
                ~suffixOffset=ThreadItemPostNumber.\"POST_NUMBER_INLINE_OFFSET",
                ~suffix=!limitLines && showPostNumber
                  ? <ThreadItemPostNumber value=numbering />
                  : ReactElements.undefined,
              ),
            )}
            {limitLines
              ? <NativeView
                  style={Style.Array([
                    RescriptUi.flexRow,
                    RescriptUi.alignCenter,
                    RescriptUi.gapXs,
                  ])}
                >
                  {React.jsx(
                    PostPresentationUi.showMore,
                    {style: Style.Array([RescriptUi.textMd]), onPress: onPressShowMore},
                  )}
                  <ThreadItemPostNumber inline=false value=numbering />
                </NativeView>
              : ReactElements.falseNode}
          </NativeView>
        : <ThreadItemPostNumber inline=false value=numbering />
    , (limitLines, authorHandle, numbering, richText, showPostNumber))
    let translation = React.useMemo1(() => <Translated hideTranslateLink=true post />, [post])
    let offsetDependency = switch layout {
    | Linear => Nullable.make(additionalPostAlerts)
    | Tree => Nullable.undefined
    }
    let embed = React.useMemo4(() => {
      let embed = PostView.embed(post)
      JsValue.isTruthy(embed)
        ? <NativeView
            style={switch layout {
            | Linear =>
              Style.Array([
                MaybeApplyGalleryOffsetStyles.maybeApplyGalleryOffsetStyles(
                  #embed,
                  {
                    post,
                    modui: ProfileModeration.ui(moderation, "contentList"),
                    additionalCauses: additionalPostAlerts,
                  },
                ),
                RescriptUi.pbXs,
              ])
            | Tree => Style.Array([RescriptUi.pbXs])
            }}
          >
            {React.jsx(
              PostEmbed.make,
              embedProps(~embed=PostView.embed(post), ~moderation, ~viewContext=#Feed, ~post),
            )}
          </NativeView>
        : ReactElements.FalsyChild.make(embed)
    }, (layout, offsetDependency, moderation, post))
    let controls = React.useMemo7(() =>
      React.jsx(
        PostControls.make,
        switch layout {
        | Linear =>
          controlProps(
            ~post=shadowView,
            ~record,
            ~richText,
            ~onPressReply,
            ~logContext=#PostThreadItem,
            ~threadgateRecord,
            ~postNumbering=numbering,
          )
        | Tree =>
          compactControlProps(
            ~variant=#compact,
            ~post=shadowView,
            ~record,
            ~richText,
            ~onPressReply,
            ~logContext=#PostThreadItem,
            ~threadgateRecord,
            ~postNumbering=numbering,
          )
        },
      )
    , (layout, onPressReply, numbering, shadowView, record, richText, threadgateRecord))
    let debug = React.useMemo1(() => <DebugFieldDisplay subject=post />, [post])
    (alerts, text, translation, embed, controls, debug)
  }
