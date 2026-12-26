module Style = NativeStyle
module PostView = RescriptAtproto.PostView

type props = ThreadPostPresentation.props
type item = ThreadPostPresentation.item
type wrapperProps = {item: item, children: React.element}
type itemProps = {item: item}
let treeAviPlusSpace = ThreadNavigationUi.treeAviWidth + RescriptUi.gapXsValue

let \"ThreadItemTreePostOuterWrapper" = React.component(({item, children}: wrapperProps) => {
  let theme = RescriptUi.useTheme()
  let indents = Math.max(0.0, item.ui.indent - 1.0)
  React.jsx(
    ImageGallery.\"GalleryBleed",
    {
      children: <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          item.ui.indent == 1.0 && !item.ui.showParentReplyLine
            ? Style.Array([RescriptUi.borderT, Style.Object(theme.atoms.border_contrast_low)])
            : Style.False,
        ])}
      >
        {JsArray.sparseWithLength(indents)
        ->JsArray.fromArray
        ->JsArray.mapWithIndex((_, index) =>
          <NativeView
            key={PostView.uri(item.value.post) ++ "-padding-" ++ Int.toString(index)}
            style={Style.Array([
              Style.Object(theme.atoms.border_contrast_low),
              Style.Object(
                dict{
                  "borderRightWidth": JsValue.toUnknown(
                    Set.has(item.ui.skippedIndentIndices, Int.toFloat(index))
                      ? 0.0
                      : ThreadNavigationUi.replyLineWidth,
                  ),
                  "width": JsValue.toUnknown(
                    ThreadNavigationUi.treeIndent + ThreadNavigationUi.treeAviWidth / 2.0,
                  ),
                  "left": JsValue.toUnknown(1),
                },
              ),
            ])}
          />
        )
        ->React.array}
        {children}
      </NativeView>,
    },
  )
})

module OuterWrapper = {
  let make = React.memo(\"ThreadItemTreePostOuterWrapper")
}

let \"ThreadItemTreePostInnerWrapper" = React.component(({item, children}: wrapperProps) => {
  let theme = RescriptUi.useTheme()
  let outerSpace = ThreadNavigationUi.outerSpace
  // Do not set flex:1: the column must size to content, including after
  // lightbox rotation changes the parent's measured height (APP-2687).
  <NativeView
    style={Style.Array([
      Style.Object(
        dict{
          "paddingHorizontal": JsValue.toUnknown(outerSpace),
          "paddingTop": JsValue.toUnknown(outerSpace / 2.0),
        },
      ),
      item.ui.indent == 1.0
        ? Style.Array([
            !item.ui.showParentReplyLine
              ? Style.Object(dict{"paddingTop": JsValue.toUnknown(outerSpace / 1.5)})
              : Style.False,
            !item.ui.showChildReplyLine ? RescriptUi.pbSm : Style.False,
          ])
        : Style.False,
      item.ui.isLastChild && !item.ui.precedesChildReadMore
        ? Style.Array([Style.Object(dict{"paddingBottom": JsValue.toUnknown(outerSpace / 2.0)})])
        : Style.False,
    ])}
  >
    {item.ui.indent > 1.0
      ? <NativeView
          style={Style.Array([
            RescriptUi.absolute,
            Style.Object(theme.atoms.border_contrast_low),
            Style.Object(
              dict{
                "left": JsValue.toUnknown(-1),
                "top": JsValue.toUnknown(0),
                "height": JsValue.toUnknown(
                  ThreadNavigationUi.treeAviWidth / 2.0 +
                  ThreadNavigationUi.replyLineWidth / 2.0 +
                  outerSpace / 2.0,
                ),
                "width": JsValue.toUnknown(outerSpace),
                "borderLeftWidth": JsValue.toUnknown(ThreadNavigationUi.replyLineWidth),
                "borderBottomWidth": JsValue.toUnknown(ThreadNavigationUi.replyLineWidth),
                "borderBottomLeftRadius": JsValue.toUnknown(RescriptUi.roundedSmRadius),
              },
            ),
          ])}
        />
      : ReactElements.falseNode}
    {children}
  </NativeView>
})

module InnerWrapper = {
  let make = React.memo(\"ThreadItemTreePostInnerWrapper")
}

let \"ThreadItemTreeReplyChildReplyLine" = React.component(({item}: itemProps) => {
  let theme = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      RescriptUi.relative,
      RescriptUi.pt2xs,
      Style.Object(dict{"width": JsValue.toUnknown(treeAviPlusSpace)}),
    ])}
  >
    {item.ui.showChildReplyLine
      ? <NativeView
          style={Style.Array([
            RescriptUi.flex1,
            Style.Object(theme.atoms.border_contrast_low),
            Style.Object(
              dict{
                "borderRightWidth": JsValue.toUnknown(2),
                "width": JsValue.toUnknown("50%"),
                "left": JsValue.toUnknown(-1),
              },
            ),
          ])}
        />
      : ReactElements.falseNode}
  </NativeView>
})

module ChildReplyLine = {
  let make = React.memo(\"ThreadItemTreeReplyChildReplyLine")
}

let \"ThreadItemTreePostDeleted" = React.component(({item}: itemProps) => {
  let theme = RescriptUi.useTheme()
  let outerSpace = ThreadNavigationUi.outerSpace
  <OuterWrapper item>
    <InnerWrapper item>
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.roundedSm,
          Style.Object(theme.atoms.bg_contrast_25),
          Style.Object(
            dict{
              "gap": JsValue.toUnknown(6),
              "paddingHorizontal": JsValue.toUnknown(outerSpace / 2.0),
              "height": JsValue.toUnknown(ThreadNavigationUi.treeAviWidth),
            },
          ),
        ])}
      >
        {React.jsx(
          SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded",
          dict{
            "style": JsValue.toUnknown(Style.Array([Style.Object(theme.atoms.text)])),
            "width": JsValue.toUnknown(14),
          },
        )}
        <RescriptUi.Text
          style={Style.Array([Style.Object(theme.atoms.text_contrast_medium), RescriptUi.mt2xs])}
        >
          {Lingui.trans(Lingui.msgTag`Post has been deleted`)}
        </RescriptUi.Text>
      </NativeView>
      {item.ui.isLastChild && !item.ui.precedesChildReadMore
        ? <NativeView style={Style.Object(dict{"height": JsValue.toUnknown(outerSpace / 2.0)})} />
        : ReactElements.falseNode}
    </InnerWrapper>
  </OuterWrapper>
})

module Deleted = {
  let make = \"ThreadItemTreePostDeleted"
}

module SubtleHoverWrapper = {
  @react.component
  let make = (~children) => {
    let interaction = UseInteractionState.useInteractionState()
    <NativeView.Interactive
      onPointerEnter=interaction.onIn
      onPointerLeave=interaction.onOut
      style={Style.Array([RescriptUi.flex1, RescriptUi.pointer])}
    >
      <SubtleHover hover=interaction.state />
      {children}
    </NativeView.Interactive>
  }
}

type innerProps = {
  item: item,
  postShadow: PostShadow.shadowedPost,
  overrides: Nullable.t<ThreadPostPresentation.overrides>,
  onPostSuccess: Nullable.t<ThreadPostPresentation.onPostSuccess>,
  threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
}

let useHeaderNodes =
  @directive("'use no memo'") (presentation: ThreadPostPresentation.presentation) => {
    let {post, shadowView, record, moderation, postHref} = presentation
    let hiderModui = React.useMemo1(
      () => ProfileModeration.ui(moderation, "contentList"),
      [moderation],
    )
    let author = PostModeration.author(post)
    let timestamp = PostView.indexedAt(post)
    let editedAt = PostView.editedAt(shadowView)
    let topic = ThreadPostPresentation.topic(record)
    let postUri = PostView.uri(post)
    let meta = React.useMemo7(
      () =>
        React.jsx(
          PostMeta.make,
          ThreadPostPresentation.treeMetaProps(
            ~author,
            ~moderation,
            ~timestamp,
            ~editedAt,
            ~topic,
            ~postHref,
            ~postUri,
            ~avatarSize=ThreadNavigationUi.treeAviWidth,
            ~style=Style.Array([RescriptUi.pb0]),
            ~showAvatar=true,
          ),
        ),
      (moderation, author, timestamp, postUri, postHref, editedAt, topic),
    )
    (hiderModui, meta)
  }

let \"ThreadItemTreePostInner" = React.component((
  {item, postShadow, overrides, onPostSuccess, threadgateRecord}: innerProps,
) => {
  let presentation = ThreadPostPresentation.usePresentation(
    item,
    postShadow,
    threadgateRecord,
    onPostSuccess,
  )
  let {post, postHref} = presentation
  let (hiderModui, meta) = useHeaderNodes(presentation)
  let (alerts, text, translation, embed, controls, debug) = ThreadPostPresentation.useContentNodes(
    ThreadPostPresentation.Tree,
    presentation,
    threadgateRecord,
  )
  <OuterWrapper item>
    <SubtleHoverWrapper>
      <PostHider
        testID={"postThreadItem-by-" ++ ProfileModeration.handle(PostModeration.author(post))}
        href=postHref
        disabled={ThreadPostPresentation.moderationDisabled(overrides)}
        modui=hiderModui
        iconSize=42.0
        iconStyles={Style.Object(
          dict{"marginLeft": JsValue.toUnknown(2), "marginRight": JsValue.toUnknown(2)},
        )}
        profile={PostModeration.author(post)}
        interpretFilterAsBlur=true
      >
        <InnerWrapper item>
          <NativeView>
            {meta}
            <NativeView style={Style.Array([RescriptUi.flexRow])}>
              <ChildReplyLine item />
              <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.pl2xs])}>
                {alerts}
                {text}
                {translation}
                {embed}
                {controls}
                {debug}
              </NativeView>
            </NativeView>
          </NativeView>
        </InnerWrapper>
      </PostHider>
    </SubtleHoverWrapper>
  </OuterWrapper>
})

module Inner = {
  let make = React.memo(\"ThreadItemTreePostInner")
}

let \"ThreadItemTreePost" = React.component((props: props) => {
  let item = props.item
  let overrides = ThreadPostPresentation.rawOverrides(props)
  let onPostSuccess = ThreadPostPresentation.rawOnPostSuccess(props)
  let threadgateRecord = ThreadPostPresentation.rawThreadgateRecord(props)
  let postShadow = PostShadow.usePostShadow(item.value.post)
  switch postShadow {
  | PostShadow.Tombstone(_) => <Deleted item />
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

let make = \"ThreadItemTreePost"

type skeletonProps = {index: float}

let \"ThreadItemTreePostSkeleton" = React.component(@directive("'use memo'") (
  {index}: skeletonProps,
) => {
  let theme = RescriptUi.useTheme()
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
      RescriptUi.borderT,
      Style.Object(theme.atoms.border_contrast_low),
    ])}
  >
    <Skeleton.RowView style={Style.Array([RescriptUi.alignStart, RescriptUi.gapXs])}>
      <Skeleton.Round size=ThreadNavigationUi.treeAviWidth />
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
