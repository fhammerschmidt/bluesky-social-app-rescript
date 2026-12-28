module Style = NativeStyle
module PostView = RescriptAtproto.PostView
module Lex = LexiconBindings

let controlsStyle = Style.Object(
  dict{"paddingTop": JsValue.toUnknown(0.0), "marginTop": JsValue.toUnknown(-5.0)},
)

let toOneLine = text => text->String.replaceAllRegExp(/\s+/g, " ")->String.trim
let flattenLines = text => text->String.replaceAllRegExp(/[\r\n\t]/g, " ")

module AuthorView = {
  @react.component
  let make = (~profile: ProfileModeration.view) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let name = NotificationText.useDisplayName(profile)
    let href = PostUi.makeProfileLink(profile, [])
    let label = translate(Lingui.msgTag`Go to ${Lingui.Text(name)}’s profile`)
    <PostUi.ProfileHoverCard did={ProfileModeration.did(profile)}>
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.selfStart,
          RescriptUi.maxWFull,
        ])}
      >
        <RescriptUi.WebOnlyInlineLinkText
          emoji=true
          numberOfLines=1.0
          to=href
          label
          disableMismatchWarning=true
          style={Style.Array([
            RescriptUi.flexShrink,
            RescriptUi.textMd,
            RescriptUi.leadingSnug,
            RescriptUi.fontSemiBold,
            Style.Object(theme.atoms.text),
            RescriptUi.web(
              Style.Object(
                dict{
                  "direction": JsValue.toUnknown("ltr"),
                  "unicodeBidi": JsValue.toUnknown("isolate"),
                },
              ),
            ),
          ])}
        >
          {React.string(Bidi.forceLTR(name))}
        </RescriptUi.WebOnlyInlineLinkText>
        <ProfileBadges profile size=#sm style={Style.Array([RescriptUi.pl2xs])} />
        <RescriptUi.WebOnlyInlineLinkText
          emoji=true
          numberOfLines=1.0
          to=href
          label
          disableMismatchWarning=true
          disableUnderline=true
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_medium),
            Style.Object(dict{"flexShrink": JsValue.toUnknown(10.0)}),
          ])}
        >
          {React.string(
            ProfileCardMain.nonBreakingSpace ++
            Handles.sanitizeHandle(ProfileModeration.handle(profile), Some("@"), None),
          )}
        </RescriptUi.WebOnlyInlineLinkText>
      </NativeView>
    </PostUi.ProfileHoverCard>
  }
}

let \"Author" = AuthorView.make

module ContextLineView = {
  @react.component
  let make = (~icon: TEMPLATE.icon, ~children) => {
    let theme = RescriptUi.useTheme()
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}>
      {React.jsx(
        icon,
        dict{
          "size": JsValue.toUnknown("xs"),
          "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text)),
          "style": JsValue.toUnknown([RescriptUi.flexShrink0]),
        },
      )}
      <RescriptUi.Text
        emoji=true
        numberOfLines=1.0
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.textSm,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text),
        ])}
      >
        {children}
      </RescriptUi.Text>
    </NativeView>
  }
}

let \"ContextLine" = ContextLineView.make

type replyVariant = [#reply | #inReply]

module ReplyContextPost = {
  @react.component
  let make = (~post: PostView.t, ~variant: replyVariant) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let {currentAccount} = PostPresentationUi.useSession()
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let author = PostModeration.author(post)
    // Keep the translator's named placeholder `subject`.
    let subject = Bidi.forceLTR(NotificationText.useDisplayName(author))
    let isViewer = switch currentAccount {
    | Nullable.Value(account) => ProfileModeration.did(author) === account.did
    | _ => false
    }
    let isHidden = switch moderationOpts {
    | Some(opts) =>
      ProfileModeration.blur(
        ProfileModeration.ui(PostModeration.moderatePost(post, opts), "contentList"),
      )
    | None => false
    }
    let record = Lex.asType(PostPresentationUi.postSchema, PostView.record(post))->Nullable.toOption
    let preview = record->Option.mapOr("", record => toOneLine(record.text))
    let preview = if isHidden {
      translate(
        Lingui.msg({
          message: "Hidden post",
          comment: "Shown in place of the text of a post that is hidden by the viewer’s moderation settings",
        }),
      )
    } else if preview === "" && JsValue.isTruthy(PostView.embed(post)) {
      translate(
        Lingui.msg({
          message: "Post with media",
          comment: "Shown in place of the text of a post that has no text, only images, video, a link or a quoted post",
        }),
      )
    } else {
      preview
    }
    let previewStyle = Style.Array([
      RescriptUi.textSm,
      RescriptUi.leadingSnug,
      Style.Object(theme.atoms.text_contrast_medium),
    ])
    let previewNode = switch record {
    | Some(record) if preview !== "" && !isHidden =>
      <RichText
        value={SdkRichText.valueOfRichText(
          SdkRichText.make({text: flattenLines(record.text), facets: record.facets}),
        )}
        authorHandle={ProfileModeration.handle(author)}
        disableLinks=true
        emojiMultiplier=1.0
        style=previewStyle
      />
    | _ => <RescriptUi.Text emoji=true style=previewStyle>{React.string(preview)}</RescriptUi.Text>
    }
    switch (variant, isViewer) {
    | (#reply, true) =>
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`replied to you: ${Lingui.Element(previewNode)}`,
          comment: "In a notification, someone replied to the viewer’s own post. Followed by a preview of that post",
        }),
      )
    | (#reply, false) =>
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroElementTemplate`replied to <0>${Lingui.Element(
            React.string(subject),
          )}</0>: ${Lingui.Element(previewNode)}`,
          comment: "In a notification, someone replied to another person’s post. {subject} is that person’s name, followed by a preview of their post",
        }),
        dict{
          "0": <NotificationText.StrongText style=RescriptUi.textSm>
            {React.null}
          </NotificationText.StrongText>,
        },
      )
    | (#inReply, true) =>
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`in reply to you: ${Lingui.Element(previewNode)}`,
          comment: "In a notification about a mention or quote, the post is a reply to the viewer’s own post. Followed by a preview of that post",
        }),
      )
    | (#inReply, false) =>
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroElementTemplate`in reply to <0>${Lingui.Element(
            React.string(subject),
          )}</0>: ${Lingui.Element(previewNode)}`,
          comment: "In a notification about a mention or quote, the post is a reply to another person’s post. {subject} is that person’s name, followed by a preview of their post",
        }),
        dict{
          "0": <NotificationText.StrongText style=RescriptUi.textSm>
            {React.null}
          </NotificationText.StrongText>,
        },
      )
    }
  }
}

module ReplyContextView = {
  @react.component
  let make = (~parent: GroupedNotificationTypes.parentPost, ~variant: replyVariant=#reply) =>
    <ContextLineView icon=SvgIconArrow.\"ArrowCornerDownRight_Stroke2_Corner2_Rounded">
      {switch parent {
      | Post({post}) => <ReplyContextPost post variant />
      | Blocked(_) =>
        <RescriptUi.Text>
          {variant === #reply
            ? Lingui.trans(Lingui.msgTag`replied to a blocked post`)
            : Lingui.trans(Lingui.msgTag`in reply to a blocked post`)}
        </RescriptUi.Text>
      | NotFound(_) =>
        <RescriptUi.Text>
          {variant === #reply
            ? Lingui.trans(Lingui.msgTag`replied to a deleted post`)
            : Lingui.trans(Lingui.msgTag`in reply to a deleted post`)}
        </RescriptUi.Text>
      }}
    </ContextLineView>
}

let \"ReplyContext" = ReplyContextView.make

let rendersEmbed = embed =>
  switch Post.parseEmbed(embed) {
  | Labeler(_) | Unknown(_) => false
  | _ => true
  }

module PostBodyView = {
  @react.component
  let make = (~post: PostView.t) => {
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let record = Lex.asType(PostPresentationUi.postSchema, PostView.record(post))->Nullable.toOption
    let richText = switch record {
    | Some(record) if String.trim(record.text) !== "" =>
      Some(SdkRichText.make({text: record.text, facets: record.facets}))
    | _ => None
    }
    let (limitLines, setLimitLines) = ReactState.useLazyBoolState(() =>
      Helpers.countLines(richText->Option.map(SdkRichText.text)->Nullable.fromOption) >=
      PostPresentationUi.maxPostLines
    )
    let moderation = moderationOpts->Option.map(opts => PostModeration.moderatePost(post, opts))
    let embed = PostView.embed(post)
    let hasEmbed = JsValue.isTruthy(embed) && rendersEmbed(embed)
    let onPressShowMore = event => {
      RescriptUi.preventDefault(event)
      RescriptUi.stopPropagation(event)
      setLimitLines(false)
    }
    <ContentHider
      modui={moderation
      ->Option.map(m => ProfileModeration.ui(m, "contentView"))
      ->Nullable.fromOption}
      style={Style.Array([RescriptUi.gapSm])}
      childContainerStyle={Style.Array([RescriptUi.gapSm])}
    >
      {ReactElements.RenderChild.node(
        React.array([
          switch moderation {
          | Some(moderation) =>
            <PostAlerts post modui={ProfileModeration.ui(moderation, "contentView")} />
          | None => ReactElements.undefined
          },
          switch richText {
          | Some(richText) =>
            <NativeView>
              <RichText
                enableTags=true
                value={SdkRichText.valueOfRichText(richText)}
                authorHandle={ProfileModeration.handle(PostModeration.author(post))}
                shouldProxyLinks=true
                numberOfLines=?{limitLines
                  ? Some(Int.toFloat(PostPresentationUi.maxPostLines))
                  : None}
                style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}
              />
              {limitLines
                ? <ShowMoreTextButton
                    style={Style.Array([RescriptUi.textMd])} onPress=onPressShowMore
                  />
                : ReactElements.falseNode}
            </NativeView>
          | None => ReactElements.undefined
          },
          hasEmbed
            ? <NativeView
                style={Style.Array([
                  RescriptUi.mbXs,
                  Style.Object(
                    dict{
                      "marginTop": JsValue.toUnknown(
                        richText->Option.isSome
                          ? -RescriptUi.spaceSm
                          : -RescriptUi.spaceSm + RescriptUi.spaceXs,
                      ),
                    },
                  ),
                ])}
              >
                <PostEmbed embed moderation=?moderation post />
              </NativeView>
            : ReactElements.falseNode,
        ]),
      )}
    </ContentHider>
  }
}

let \"PostBody" = PostBodyView.make

module RecordCardView = {
  @react.component
  let make = (~embed: Post.recordView) =>
    switch Post.parseEmbedRecordView(embed) {
    | Labeler(_) | Unknown(_) => React.null
    | _ =>
      <NativeView style={Style.Object(dict{"marginTop": JsValue.toUnknown(-RescriptUi.spaceSm)})}>
        <PostEmbed
          embed={JsValue.toUnknown(
            ObjectSpread.copyUpdate(embed, () =>
              dict{"$type": JsValue.toUnknown("app.bsky.embed.record#view")}
            ),
          )}
        />
      </NativeView>
    }
}

let \"RecordCard" = RecordCardView.make

type replyParams = {
  replyTo: {
    uri: string,
    cid: string,
    text: string,
    author: ProfileModeration.view,
    embed: unknown,
    moderation: option<ProfileModeration.decision>,
    langs: Nullable.t<array<string>>,
  },
  logContext: [#PostReply],
}

type composer = {openComposer: replyParams => unknown}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

module PostActionsInner = {
  @react.component
  let make = (~post: PostView.t, ~record: PostPresentationUi.postRecord) => {
    let {openComposer} = useOpenComposer()
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let richText = SdkRichText.make({text: record.text, facets: record.facets})
    let onPressReply = () =>
      openComposer({
        replyTo: {
          uri: PostView.uri(post),
          cid: PostView.cid(post),
          text: record.text,
          author: PostModeration.author(post),
          embed: PostView.embed(post),
          moderation: moderationOpts->Option.map(opts => PostModeration.moderatePost(post, opts)),
          langs: record.langs,
        },
        logContext: #PostReply,
      })->ignore
    <PostControls post record richText onPressReply logContext=#Post style=controlsStyle />
  }
}

module PostActionsView = {
  @react.component
  let make = (~post: PostView.t) =>
    switch PostShadow.usePostShadow(post) {
    | Tombstone(_) => React.null
    | Post(shadow) =>
      let post = PostShadow.asPostView(shadow)
      switch Lex.asType(PostPresentationUi.postSchema, PostView.record(post)) {
      | Nullable.Value(record) => <PostActionsInner post record />
      | _ => React.null
      }
    }
}

let \"PostActions" = PostActionsView.make
