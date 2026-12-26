module Style = NativeStyle
module PostView = RescriptAtproto.PostView

type props = ThreadPostPresentation.props
type item = ThreadPostPresentation.item
type overrides = ThreadPostPresentation.overrides
type wrapperProps = {item: item, overrides: Nullable.t<overrides>, children: React.element}
type itemProps = {item: item}
type deletedProps = {item: item, overrides: Nullable.t<overrides>}

let \"ThreadItemPostOuterWrapper" = React.component(({item, overrides, children}: wrapperProps) => {
  let theme = RescriptUi.useTheme()
  let showTopBorder =
    !item.ui.showParentReplyLine && !ThreadPostPresentation.topBorderDisabled(overrides)
  React.jsx(
    ImageGallery.\"GalleryBleed",
    {
      children: <NativeView
        style={Style.Array([
          showTopBorder
            ? Style.Array([RescriptUi.borderT, Style.Object(theme.atoms.border_contrast_low)])
            : Style.False,
          Style.Object(dict{"paddingHorizontal": JsValue.toUnknown(ThreadNavigationUi.outerSpace)}),
          !item.ui.showChildReplyLine && !item.ui.precedesChildReadMore
            ? Style.Object(
                dict{"paddingBottom": JsValue.toUnknown(ThreadNavigationUi.outerSpace / 2.0)},
              )
            : Style.False,
        ])}
      >
        {children}
      </NativeView>,
    },
  )
})

module OuterWrapper = {
  let make = React.memo(\"ThreadItemPostOuterWrapper")
}

let \"ThreadItemPostParentReplyLine" = React.component(({item}: itemProps) => {
  let theme = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([RescriptUi.flexRow, Style.Object(dict{"height": JsValue.toUnknown(12)})])}
  >
    <NativeView
      style={Style.Object(dict{"width": JsValue.toUnknown(ThreadNavigationUi.linearAviWidth)})}
    >
      {item.ui.showParentReplyLine
        ? <NativeView
            style={Style.Array([
              RescriptUi.mxAuto,
              RescriptUi.flex1,
              RescriptUi.mbXs,
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(ThreadNavigationUi.replyLineWidth),
                  "backgroundColor": JsValue.toUnknown(
                    RescriptUi.borderColor(theme.atoms.border_contrast_low),
                  ),
                },
              ),
            ])}
          />
        : ReactElements.falseNode}
    </NativeView>
  </NativeView>
})

module ParentReplyLine = {
  let make = React.memo(\"ThreadItemPostParentReplyLine")
}

let \"ThreadItemPostDeleted" = React.component(({item, overrides}: deletedProps) => {
  let theme = RescriptUi.useTheme()
  <OuterWrapper item overrides>
    <ParentReplyLine item />
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.pyMd,
        RescriptUi.roundedSm,
        Style.Object(theme.atoms.bg_contrast_25),
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.justifyCenter,
          Style.Object(dict{"width": JsValue.toUnknown(ThreadNavigationUi.linearAviWidth)}),
        ])}
      >
        {React.jsx(
          SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded",
          dict{
            "style": JsValue.toUnknown(
              Style.Array([Style.Object(theme.atoms.text_contrast_medium)]),
            ),
          },
        )}
      </NativeView>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.fontSemiBold,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Post has been deleted`)}
      </RescriptUi.Text>
    </NativeView>
    <NativeView style={Style.Array([Style.Object(dict{"height": JsValue.toUnknown(4)})])} />
  </OuterWrapper>
})

module Deleted = {
  let make = \"ThreadItemPostDeleted"
}

module SubtleHoverWrapper = {
  @react.component
  let make = (~children) => {
    let interaction = UseInteractionState.useInteractionState()
    <NativeView.Interactive
      onPointerEnter=interaction.onIn onPointerLeave=interaction.onOut style=RescriptUi.pointer
    >
      <SubtleHover hover=interaction.state />
      {children}
    </NativeView.Interactive>
  }
}

type innerProps = {
  item: item,
  postShadow: PostShadow.shadowedPost,
  overrides: Nullable.t<overrides>,
  onPostSuccess: Nullable.t<ThreadPostPresentation.onPostSuccess>,
  threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
}

// Preserve independently cached nodes from the original production compiler:
// revealing text must not rerender post metadata, translation, embeds or controls.
let useStaticNodes =
  @directive("'use no memo'") (
    presentation: ThreadPostPresentation.presentation,
    threadgateRecord,
  ) => {
    let {
      post,
      shadowView,
      record,
      numbering,
      moderation,
      richText,
      postHref,
      additionalPostAlerts,
      onPressReply,
    } = presentation
    let hiderModui = React.useMemo1(
      () => ProfileModeration.ui(moderation, "contentList"),
      [moderation],
    )
    let avatarModui = React.useMemo1(() => ProfileModeration.ui(moderation, "avatar"), [moderation])
    let metaStyle = React.useMemo3(() => Style.Array([
      RescriptUi.pbXs,
      MaybeApplyGalleryOffsetStyles.maybeApplyGalleryOffsetStyles(
        #meta,
        {
          post,
          modui: ProfileModeration.ui(moderation, "contentList"),
          additionalCauses: additionalPostAlerts,
        },
      ),
    ]), (additionalPostAlerts, moderation, post))
    let author = PostModeration.author(post)
    let timestamp = PostView.indexedAt(post)
    let editedAt = PostView.editedAt(shadowView)
    let topic = ThreadPostPresentation.topic(record)
    let postUri = PostView.uri(post)
    let meta = ReactState.useMemo8(
      () =>
        React.jsx(
          PostMeta.make,
          ThreadPostPresentation.metaProps(
            ~author,
            ~moderation,
            ~timestamp,
            ~editedAt,
            ~topic,
            ~postHref,
            ~postUri,
            ~style=metaStyle,
          ),
        ),
      (moderation, author, timestamp, postUri, postHref, editedAt, topic, metaStyle),
    )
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
    let translation = React.useMemo1(() => <Translated hideTranslateLink=true post />, [post])
    let embed = React.useMemo3(() => {
      let embed = PostView.embed(post)
      JsValue.isTruthy(embed)
        ? <NativeView
            style={Style.Array([
              MaybeApplyGalleryOffsetStyles.maybeApplyGalleryOffsetStyles(
                #embed,
                {
                  post,
                  modui: ProfileModeration.ui(moderation, "contentList"),
                  additionalCauses: additionalPostAlerts,
                },
              ),
              RescriptUi.pbXs,
            ])}
          >
            {React.jsx(
              PostEmbed.make,
              ThreadPostPresentation.embedProps(
                ~embed=PostView.embed(post),
                ~moderation,
                ~viewContext=#Feed,
                ~post,
              ),
            )}
          </NativeView>
        : ReactElements.FalsyChild.make(embed)
    }, (additionalPostAlerts, moderation, post))
    let controls = React.useMemo6(
      () =>
        React.jsx(
          PostControls.make,
          ThreadPostPresentation.controlProps(
            ~post=shadowView,
            ~record,
            ~richText,
            ~onPressReply,
            ~logContext=#PostThreadItem,
            ~threadgateRecord,
            ~postNumbering=numbering,
          ),
        ),
      (onPressReply, numbering, shadowView, record, richText, threadgateRecord),
    )
    let debug = React.useMemo1(
      () => <ThreadPostPresentation.DebugFieldDisplay subject=post />,
      [post],
    )
    (hiderModui, avatarModui, meta, alerts, translation, embed, controls, debug)
  }

let \"ThreadItemPostInner" = React.component((
  {item, postShadow, overrides, onPostSuccess, threadgateRecord}: innerProps,
) => {
  let theme = RescriptUi.useTheme()
  let presentation = ThreadPostPresentation.usePresentation(
    item,
    postShadow,
    threadgateRecord,
    onPostSuccess,
  )
  let {
    post,
    numbering,
    richText,
    limitLines,
    showPostNumber,
    postHref,
    onPressShowMore,
  } = presentation
  let live = LiveStatusTypes.isActive(
    PostPresentationUi.useActorStatus(PostModeration.author(post)),
  )
  let (hiderModui, avatarModui, meta, alerts, translation, embed, controls, debug) = useStaticNodes(
    presentation,
    threadgateRecord,
  )
  <SubtleHoverWrapper>
    <OuterWrapper item overrides>
      <PostHider
        testID={"postThreadItem-by-" ++ ProfileModeration.handle(PostModeration.author(post))}
        href=postHref
        disabled={ThreadPostPresentation.moderationDisabled(overrides)}
        modui=hiderModui
        hiderStyle={Style.Array([RescriptUi.pl0, RescriptUi.pr2xs, RescriptUi.bgTransparent])}
        iconSize=ThreadNavigationUi.linearAviWidth
        iconStyles={Style.Array([RescriptUi.mrXs])}
        profile={PostModeration.author(post)}
        interpretFilterAsBlur=true
      >
        <ParentReplyLine item />
        <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapMd])}>
          <NativeView>
            <ThreadPostPresentation.Avatar
              size=ThreadNavigationUi.linearAviWidth
              profile={PostModeration.author(post)}
              moderation=avatarModui
              kind={ThreadPostPresentation.avatarKind(PostModeration.author(post))}
              live
            />
            {item.ui.showChildReplyLine || item.ui.precedesChildReadMore
              ? <NativeView
                  style={Style.Array([
                    RescriptUi.mxAuto,
                    RescriptUi.mtXs,
                    RescriptUi.flex1,
                    Style.Object(
                      dict{
                        "width": JsValue.toUnknown(ThreadNavigationUi.replyLineWidth),
                        "backgroundColor": JsValue.toUnknown(
                          RescriptUi.borderColor(theme.atoms.border_contrast_low),
                        ),
                      },
                    ),
                  ])}
                />
              : ReactElements.falseNode}
          </NativeView>
          <NativeView style={Style.Array([RescriptUi.flex1])}>
            {meta}
            {alerts}
            {JsValue.isTruthy(SdkRichText.text(richText))
              ? <NativeView style={Style.Array([PostPresentationUi.mb2xs])}>
                  {React.jsx(
                    RichText.make,
                    ThreadPostPresentation.richProps(
                      ~enableTags=true,
                      ~value=SdkRichText.valueOfRichText(richText),
                      ~style=Style.Array([RescriptUi.flex1, RescriptUi.textMd]),
                      ~numberOfLines=limitLines
                        ? Nullable.make(Int.toFloat(PostPresentationUi.maxPostLines))
                        : Nullable.undefined,
                      ~authorHandle=ProfileModeration.handle(PostModeration.author(post)),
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
              : <ThreadItemPostNumber inline=false value=numbering />}
            {translation}
            {embed}
            {controls}
            {debug}
          </NativeView>
        </NativeView>
      </PostHider>
    </OuterWrapper>
  </SubtleHoverWrapper>
})

module Inner = {
  let make = React.memo(\"ThreadItemPostInner")
}

let \"ThreadItemPost" = React.component((props: props) => {
  let item = props.item
  let overrides = ThreadPostPresentation.rawOverrides(props)
  let onPostSuccess = ThreadPostPresentation.rawOnPostSuccess(props)
  let threadgateRecord = ThreadPostPresentation.rawThreadgateRecord(props)
  let postShadow = PostShadow.usePostShadow(item.value.post)
  switch postShadow {
  | PostShadow.Tombstone(_) => <Deleted item overrides />
  | Post(postShadow) =>
    React.jsxKeyed(
      ReportDialogMetadataContext.\"Provider",
      {
        children: Some(<Inner item postShadow threadgateRecord overrides onPostSuccess />),
      },
      ~key=PostView.uri(PostShadow.asPostView(postShadow)),
      (),
    )
  }
})

let make = \"ThreadItemPost"

type skeletonProps = {index: float}

let \"ThreadItemPostSkeleton" = React.component(@directive("'use memo'") (
  {index}: skeletonProps,
) => {
  let outerSpace = ThreadNavigationUi.outerSpace
  let even = Float.mod(index, 2.0) == 0.0
  <NativeView
    style={Style.Array([
      Style.Object(
        dict{
          "paddingHorizontal": JsValue.toUnknown(outerSpace),
          "paddingVertical": JsValue.toUnknown(outerSpace / 1.5),
        },
      ),
      RescriptUi.gapMd,
    ])}
  >
    <Skeleton.RowView style={Style.Array([RescriptUi.alignStart, RescriptUi.gapMd])}>
      <Skeleton.Round size=ThreadNavigationUi.linearAviWidth />
      <Skeleton.Column style={Style.Array([RescriptUi.gapXs])}>
        <Skeleton.RowView style={Style.Array([RescriptUi.gapSm])}>
          <Skeleton.TextLine
            style={Style.Array([
              RescriptUi.textMd,
              Style.Object(dict{"width": JsValue.toUnknown("20%")}),
            ])}
          />
          <Skeleton.TextLine
            blend=true
            style={Style.Array([
              RescriptUi.textMd,
              Style.Object(dict{"width": JsValue.toUnknown("30%")}),
            ])}
          />
        </Skeleton.RowView>
        <Skeleton.Column>
          {even
            ? <>
                <Skeleton.TextLine
                  blend=true
                  style={Style.Array([
                    RescriptUi.textMd,
                    Style.Object(dict{"width": JsValue.toUnknown("100%")}),
                  ])}
                />
                <Skeleton.TextLine
                  blend=true
                  style={Style.Array([
                    RescriptUi.textMd,
                    Style.Object(dict{"width": JsValue.toUnknown("60%")}),
                  ])}
                />
              </>
            : <Skeleton.TextLine
                blend=true
                style={Style.Array([
                  RescriptUi.textMd,
                  Style.Object(dict{"width": JsValue.toUnknown("60%")}),
                ])}
              />}
        </Skeleton.Column>
        {React.jsx(PostControls.\"PostControlsSkeleton", {})}
      </Skeleton.Column>
    </Skeleton.RowView>
  </NativeView>
})
