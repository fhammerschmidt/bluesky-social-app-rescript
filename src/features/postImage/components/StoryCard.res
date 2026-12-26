module Style = NativeStyle

let color = color => Style.Object(dict{"color": JsValue.toUnknown(color)})

let dayColors: StoryMediaModel.colors = {
  background: "#FFFFFF",
  text: "#232E3E",
  muted: "#8492A6",
  hairline: "#EBEEF2",
  link: "#0560FF",
  outline: "transparent",
}

// The card's ThemeProvider selects the app's Dim theme at night.
let useCardColors = sky => {
  let theme = RescriptUi.useTheme()
  sky === #day
    ? dayColors
    : {
        background: RescriptUi.backgroundColor(theme.atoms.bg),
        text: RescriptUi.color(theme.atoms.text),
        muted: RescriptUi.color(theme.atoms.text_contrast_medium),
        hairline: RescriptUi.borderColor(theme.atoms.border_contrast_low),
        link: RescriptUi.color(theme.atoms.text_link),
        outline: "rgba(255,255,255,0.16)",
      }
}

let useModeration = post =>
  switch PostUi.useModerationOpts() {
  | Nullable.Value(options) if JsValue.isTruthy(options) =>
    Nullable.make(PostModeration.moderatePost(post, options))
  | _ => Nullable.undefined
  }

let moderationUi = (decision, context) =>
  switch decision {
  | Nullable.Value(decision) => Nullable.make(ProfileModeration.ui(decision, context))
  | _ => Nullable.undefined
  }

let avatarKind = profile =>
  switch ProfileModeration.associated(profile) {
  | Some(associated) if JsValue.isTruthy(associated.labeler) => #labeler
  | _ => #user
  }

@obj
external mainAvatarProps: (
  ~avatar: Nullable.t<string>,
  ~size: float,
  ~\"type": AvatarReadOnly.kind,
  ~moderation: Nullable.t<ProfileModeration.ui>,
) => AvatarReadOnly.props = ""

@obj
external quoteAvatarProps: (
  ~avatar: Nullable.t<string>,
  ~size: float,
  ~moderation: Nullable.t<ProfileModeration.ui>,
  ~\"type": AvatarReadOnly.kind,
) => AvatarReadOnly.props = ""

@obj
external verificationProps: (~profile: ProfileModeration.view) => VerificationState.simpleProps = ""

let icon = (component, size, fill) =>
  React.jsx(component, dict{"size": JsValue.toUnknown(size), "fill": JsValue.toUnknown(fill)})

module Mark = {
  type props = {width: float, fill: string}
  @module("#/view/icons/Logomark") external make: React.component<props> = "Logomark"
}

module Butterfly = {
  type props = {}

  let make = React.component(@directive("'use memo'") (_props: props) =>
    <NativeView
      style={Style.Array([
        RescriptUi.absolute,
        Style.Object(
          dict{
            "top": JsValue.toUnknown(18.0),
            "right": JsValue.toUnknown(18.0),
            "zIndex": JsValue.toUnknown(2.0),
          },
        ),
      ])}
    >
      <Mark width={64.0 / 3.0} fill="#0560FF" />
    </NativeView>
  )
}

module RichText = {
  type props = {
    value: SdkRichText.t,
    colors: StoryMediaModel.colors,
    numberOfLines: Nullable.t<float>,
    style: Style.t,
    suffix: Nullable.t<React.element>,
  }

  @obj
  external textProps: (
    ~emoji: bool,
    ~numberOfLines: Nullable.t<float>,
    ~style: Style.t,
    ~children: React.element,
  ) => RescriptUi.Text.props = ""

  let make = React.component(@directive("'use memo'") (props: props) => {
    let value = props.value
    let colors = props.colors
    let suffix = props.suffix
    let text = SdkRichText.text(value)
    let hasFacets = switch SdkRichText.facetsRaw(value) {
    | Nullable.Value(facets) => JsValue.isTruthy(JsArray.rawLength(facets))
    | _ => false
    }
    let isEmojiOnly = !hasFacets && RescriptUi.isOnlyEmoji(text)
    let fontSize = switch RescriptUi.flattenNativeStyle(props.style) {
    | Nullable.Value(style) =>
      switch style.fontSize {
      | Nullable.Value(size) => size
      | _ => RescriptUi.atomFontSize(RescriptUi.textSm)
      }
    | _ => RescriptUi.atomFontSize(RescriptUi.textSm)
    }
    let baseStyle = Style.Array([
      props.style,
      TextDirection.isRTLText(text)
        ? Style.Object(dict{"textAlign": JsValue.toUnknown("right")})
        : Style.Null,
      isEmojiOnly ? Style.Object(dict{"fontSize": JsValue.toUnknown(fontSize * 1.85)}) : Style.Null,
    ])
    let textStyle = Style.Array([baseStyle, color(colors.text)])
    let linkStyle = Style.Array([baseStyle, color(colors.link)])
    let segments: array<React.element> = []
    let key = ref(0.0)
    // Plain-text link color: the exported story has no interactive link targets.
    for segment of SdkRichText.segments(value) {
      let link = SdkRichText.segmentLinkRaw(segment)
      let mention = SdkRichText.segmentMentionRaw(segment)
      let tag = SdkRichText.segmentTagRaw(segment)
      let node = if JsValue.isTruthy(link) && LexiconBindings.matches(LexiconBindings.link, link) {
        ReactElements.jsxNumericKey(
          RescriptUi.Text.make,
          {
            emoji: true,
            style: linkStyle,
            children: React.string(UrlHelpers.toShortUrl(SdkRichText.segmentText(segment))),
          },
          key.contents,
        )
      } else if (
        (JsValue.isTruthy(mention) && LexiconBindings.matches(LexiconBindings.mention, mention)) ||
          (JsValue.isTruthy(tag) && LexiconBindings.matches(LexiconBindings.tag, tag))
      ) {
        ReactElements.jsxNumericKey(
          RescriptUi.Text.make,
          {emoji: true, style: linkStyle, children: React.string(SdkRichText.segmentText(segment))},
          key.contents,
        )
      } else {
        React.string(SdkRichText.segmentText(segment))
      }
      segments->Array.push(node)->ignore
      key.contents = key.contents + 1.0
    }

    React.jsxs(
      RescriptUi.Text.make,
      textProps(
        ~emoji=true,
        ~numberOfLines=props.numberOfLines,
        ~style=Style.Array([
          textStyle,
          JsValue.isTruthy(suffix)
            ? RescriptUi.android(
                Style.Object(
                  dict{
                    "paddingBottom": JsValue.toUnknown(
                      ThreadItemPostNumber.\"POST_NUMBER_INLINE_OFFSET",
                    ),
                    "marginBottom": JsValue.toUnknown(
                      -ThreadItemPostNumber.\"POST_NUMBER_INLINE_OFFSET",
                    ),
                  },
                ),
              )
            : Style.Null,
        ]),
        ~children=React.array([
          React.array(segments),
          JsValue.isTruthy(suffix) ? React.string(" ") : React.null,
          switch suffix {
          | Nullable.Value(suffix) => suffix
          | Nullable.Null => React.null
          | Undefined => ReactElements.undefined
          },
        ]),
      ),
    )
  })
}

module UnavailableQuote = {
  type props = {reason: StoryMediaModel.unavailable, colors: StoryMediaModel.colors}

  let make = React.component(@directive("'use memo'") (props: props) => {
    let colors = props.colors
    <NativeView
      style={Style.Array([
        RescriptUi.mtSm,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapXs,
        RescriptUi.pMd,
        RescriptUi.roundedSm,
        Style.Object(
          dict{
            "borderWidth": JsValue.toUnknown(1.0),
            "borderColor": JsValue.toUnknown(colors.hairline),
          },
        ),
      ])}
    >
      {icon(SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded", "sm", colors.muted)}
      <RescriptUi.Text style={Style.Array([RescriptUi.textSm, color(colors.muted)])}>
        {switch props.reason {
        | #deleted => React.jsx(Lingui.transComponent, Lingui.msgTag`Deleted`)
        | #blocked => React.jsx(Lingui.transComponent, Lingui.msgTag`Blocked`)
        | #removed => React.jsx(Lingui.transComponent, Lingui.msgTag`Removed by author`)
        }}
      </RescriptUi.Text>
    </NativeView>
  })
}

module Quote = {
  type props = {quoted: StoryMediaModel.quoted, colors: StoryMediaModel.colors}

  let make = React.component(@directive("'use memo'") (props: props) => {
    let quoted = props.quoted
    let colors = props.colors
    // Moderate the quoted post itself; the quoting post has downgraded labels.
    let moderation = useModeration(quoted.view)
    let name = CreateSanitizedDisplayName.createSanitizedDisplayName(
      quoted.author,
      Some(false),
      moderationUi(moderation, "displayName"),
    )
    let numbering = Nullable.make(quoted.numbering)
    let showPostNumber = ThreadItemPostNumber.useHasThreadItemPostNumber(numbering)
    let hasText = JsValue.isTruthy(String.trim(SdkRichText.text(quoted.richText)))
    <NativeView
      style={Style.Array([
        RescriptUi.mtSm,
        RescriptUi.pySm,
        RescriptUi.pxSm,
        Style.Object(
          dict{
            "borderWidth": JsValue.toUnknown(1.0),
            "borderColor": JsValue.toUnknown(colors.hairline),
            "borderRadius": JsValue.toUnknown(14.0),
            "borderCurve": JsValue.toUnknown("continuous"),
          },
        ),
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.gapXs,
          RescriptUi.mbXs,
        ])}
      >
        {React.jsx(
          UserAvatar.\"UserAvatar",
          quoteAvatarProps(
            ~avatar=ProfileModeration.avatar(quoted.author),
            ~size=40.0 / 3.0,
            ~moderation=moderationUi(moderation, "avatar"),
            ~\"type"=avatarKind(quoted.author),
          ),
        )}
        <RescriptUi.Text
          emoji=true
          numberOfLines=1.0
          style={Style.Array([
            RescriptUi.flexShrink,
            RescriptUi.text2Xs,
            RescriptUi.fontBold,
            color(colors.text),
          ])}
        >
          {React.string(name)}
        </RescriptUi.Text>
        <RescriptUi.Text
          numberOfLines=1.0
          style={Style.Array([RescriptUi.flexShrink, RescriptUi.text2Xs, color(colors.muted)])}
        >
          {React.string(
            Handles.sanitizeHandle(ProfileModeration.handle(quoted.author), Some("@"), None),
          )}
        </RescriptUi.Text>
      </NativeView>
      {hasText
        ? <RichText
            value=quoted.richText
            colors
            numberOfLines={Nullable.make(4.0)}
            style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}
            suffix=Nullable.undefined
          />
        : React.null}
      {showPostNumber
        ? <NativeView style={Style.Array([hasText ? RescriptUi.mtXs : Style.False])}>
            <ThreadItemPostNumber inline=false value=numbering />
          </NativeView>
        : React.null}
    </NativeView>
  })
}

type props = {
  post: RescriptAtproto.PostView.t,
  postNumbering: Nullable.t<Const.numbering>,
  text: string,
  record: Nullable.t<PostPresentationUi.postRecord>,
  sky: Const.sky,
  mediaScale: float,
  onMediaLayout: float => unit,
}

type stat = {key: string, icon: TEMPLATE.icon, count: float}
let count = count => count->Nullable.toOption->Option.getOr(0.0)

let useMediaNode =
  @directive("'use no memo'") (colors, media, mediaScale, moderation, onMediaLayout) =>
    // Preserve the original independently cached media JSX and native layout handler.
    React.useMemo5(() =>
      JsValue.isTruthy(media)
        ? <NativeView
            style={Style.Array([RescriptUi.mtSm, RescriptUi.alignStart])}
            onLayout={event => onMediaLayout(event.nativeEvent["layout"].height)}
          >
            <NativeView
              style={Style.Object(
                dict{"width": JsValue.toUnknown(`${JsValue.toString(mediaScale * 100.0)}%`)},
              )}
            >
              <StoryMedia embed=media moderation colors />
            </NativeView>
          </NativeView>
        : React.null
    , (colors, media, mediaScale, moderation, onMediaLayout))

let \"StoryCard" = React.component(@directive("'use memo'") (props: props) => {
  let post = props.post
  let postNumbering = props.postNumbering
  let text = props.text
  let record = props.record
  let sky = props.sky
  let mediaScale = props.mediaScale
  let onMediaLayout = props.onMediaLayout
  let colors = useCardColors(sky)
  let {i18n} = Lingui.useLingui()
  let moderation = useModeration(post)
  let displayName = CreateSanitizedDisplayName.createSanitizedDisplayName(
    PostModeration.author(post),
    Some(false),
    moderationUi(moderation, "displayName"),
  )
  let verification = VerificationState.useSimpleVerificationState(
    verificationProps(~profile=PostModeration.author(post)),
  )
  let richText = SdkRichText.make({
    text,
    facets: switch record {
    | Nullable.Value(record) => record.facets
    | _ => None
    },
  })
  let result = StoryMediaModel.getStoryEmbed(post)
  let media = StoryMediaModel.mediaValue(result)
  let quoted = StoryMediaModel.quotedValue(result)
  let unavailable = StoryMediaModel.unavailableValue(result)
  let textSize = String.length(text) < 160 ? RescriptUi.textMd : RescriptUi.textSm
  let showPostNumber = ThreadItemPostNumber.useHasThreadItemPostNumber(postNumbering)
  let isTextCapped =
    JsValue.isTruthy(media) || JsValue.isTruthy(quoted) || JsValue.isTruthy(unavailable)
  let hasText = JsValue.isTruthy(String.trim(text))
  let stats: array<stat> = [
    {
      key: "like",
      icon: SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded",
      count: count(RescriptAtproto.PostView.likeCount(post)),
    },
    {
      key: "reply",
      icon: SvgIconBubble.\"Bubble_Stroke2_Corner2_Rounded",
      count: count(RescriptAtproto.PostView.replyCount(post)),
    },
    {
      key: "repost",
      icon: SvgIconRepost.\"Repost_Stroke2_Corner2_Rounded",
      count: count(RescriptAtproto.PostView.repostCount(post)),
    },
  ]->JsArray.filter(stat => stat.count > 0.0)
  let mediaNode = useMediaNode(colors, media, mediaScale, moderation, onMediaLayout)
  <NativeView
    style={Style.Object(
      dict{
        "width": JsValue.toUnknown(StoryGeometry.cardWidth),
        "paddingTop": JsValue.toUnknown(44.0 / 3.0),
        "paddingHorizontal": JsValue.toUnknown(16.0),
        "paddingBottom": JsValue.toUnknown(14.0),
        "borderRadius": JsValue.toUnknown(80.0 / 3.0),
        "borderCurve": JsValue.toUnknown("continuous"),
        "backgroundColor": JsValue.toUnknown(colors.background),
        "borderWidth": JsValue.toUnknown(NativeApi.StyleSheet.value.hairlineWidth * 2.0),
        "borderColor": JsValue.toUnknown(colors.outline),
        // Native elevation shadows do not survive Android image capture.
        "boxShadow": JsValue.toUnknown("0 4px 16px rgba(0, 40, 120, 0.1)"),
      },
    )}
  >
    <Butterfly />
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapSm,
        RescriptUi.mbSm,
        Style.Object(dict{"paddingRight": JsValue.toUnknown(88.0 / 3.0)}),
      ])}
    >
      {React.jsx(
        UserAvatar.\"UserAvatar",
        mainAvatarProps(
          ~avatar=ProfileModeration.avatar(PostModeration.author(post)),
          ~size=92.0 / 3.0,
          ~\"type"=avatarKind(PostModeration.author(post)),
          ~moderation=moderationUi(moderation, "avatar"),
        ),
      )}
      <NativeView style={Style.Array([RescriptUi.flex1])}>
        <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter])}>
          <RescriptUi.Text
            emoji=true
            numberOfLines=1.0
            style={Style.Array([
              RescriptUi.flexShrink,
              RescriptUi.textSm,
              RescriptUi.fontBold,
              color(colors.text),
            ])}
          >
            {React.string(displayName)}
          </RescriptUi.Text>
          {verification.showBadge
            ? <NativeView style={Style.Array([RescriptUi.pl2xs])}>
                {React.jsx(
                  VerificationCheck.make,
                  dict{
                    "verifier": JsValue.toUnknown(verification.role === #verifier),
                    "width": JsValue.toUnknown(10.0),
                  },
                )}
              </NativeView>
            : ReactElements.falseNode}
        </NativeView>
        <RescriptUi.Text
          numberOfLines=1.0 style={Style.Array([RescriptUi.textXs, color(colors.muted)])}
        >
          {React.string(
            Handles.sanitizeHandle(
              ProfileModeration.handle(PostModeration.author(post)),
              Some("@"),
              None,
            ),
          )}
        </RescriptUi.Text>
      </NativeView>
    </NativeView>
    {hasText
      ? <RichText
          value=richText
          colors
          numberOfLines={isTextCapped ? Nullable.make(6.0) : Nullable.undefined}
          style={Style.Array([textSize, RescriptUi.leadingSnug])}
          suffix={showPostNumber && !isTextCapped
            ? Nullable.make(<ThreadItemPostNumber value=postNumbering />)
            : Nullable.undefined}
        />
      : React.null}
    {showPostNumber && (!hasText || isTextCapped)
      ? <NativeView style={Style.Array([hasText ? RescriptUi.mtXs : Style.False])}>
          <ThreadItemPostNumber inline=false value=postNumbering />
        </NativeView>
      : React.null}
    {mediaNode}
    {switch quoted {
    | Nullable.Value(quoted) => <Quote quoted colors />
    | _ => React.null
    }}
    {switch unavailable {
    | Nullable.Value(reason) => <UnavailableQuote reason colors />
    | _ => React.null
    }}
    <RescriptUi.Text
      style={Style.Array([RescriptUi.mtSm, RescriptUi.text2Xs, color(colors.muted)])}
    >
      {React.string(
        Lingui.dateWithOptions(
          i18n,
          Date.fromString(RescriptAtproto.PostView.indexedAt(post)),
          {dateStyle: #long},
        ),
      )}
    </RescriptUi.Text>
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapMd,
        RescriptUi.mtXs,
        Style.Object(
          dict{
            "paddingTop": JsValue.toUnknown(6.0),
            "borderTopWidth": JsValue.toUnknown(1.0),
            "borderTopColor": JsValue.toUnknown(colors.hairline),
          },
        ),
      ])}
    >
      {stats
      ->JsArray.map(stat =>
        <NativeView
          key=stat.key
          style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
        >
          {React.jsx(
            stat.icon,
            dict{"width": JsValue.toUnknown(44.0 / 3.0), "fill": JsValue.toUnknown(colors.text)},
          )}
          <RescriptUi.Text
            style={Style.Array([RescriptUi.text2Xs, RescriptUi.fontSemiBold, color(colors.text)])}
          >
            {React.string(TopicPickerUi.formatCount(i18n, stat.count))}
          </RescriptUi.Text>
        </NativeView>
      )
      ->React.array}
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.text2Xs,
          RescriptUi.fontMedium,
          Style.Object(
            dict{"marginLeft": JsValue.toUnknown("auto"), "color": JsValue.toUnknown(colors.text)},
          ),
        ])}
      >
        {React.string("bsky.app")}
      </RescriptUi.Text>
    </NativeView>
  </NativeView>
})

let make = \"StoryCard"
