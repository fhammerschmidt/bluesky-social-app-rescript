module Style = NativeStyle
module Post = RescriptAtproto.PostView

module HiderOuter = {
  let make = Hider.\"Outer"
}

module HiderMask = {
  let make = Hider.\"Mask"
}

module HiderContent = {
  let make = Hider.\"Content"
}

module Link = {
  type route = {screen: [#VideoFeed], params: VideoFeedSource.t}

  type props = {
    accessibilityHint?: string,
    label: string,
    to: route,
    onPress: unit => unit,
    onPressIn: unit => unit,
    onPressOut: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

type props = {
  post: Post.t,
  sourceContext: VideoFeedSource.t,
  moderation: ProfileModeration.decision,
  onInteract?: unit => unit,
}

type cardKind = Full | Compact

let blackColor = theme =>
  RescriptUi.selectThemeColor(
    RescriptUi.themeName(theme),
    {
      light: RescriptUi.black(theme.palette),
      dark: RescriptUi.backgroundColor(theme.atoms.bg_contrast_25),
      dim: `hsl(${Int.toString(ColorGeneration.\"BLUE_HUE")}, 28%, 6%)`,
    },
  )

let useMergedModeration = moderation => React.useMemo1(() => {
    let list = ProfileModeration.ui(moderation, "contentList")
    let media = ProfileModeration.ui(moderation, "contentMedia")
    ProfileModeration.setAlerts(
      list,
      Array.concat(ProfileModeration.alerts(list), ProfileModeration.alerts(media)),
    )
    ProfileModeration.setBlurs(
      list,
      Array.concat(ProfileModeration.blurs(list), ProfileModeration.blurs(media)),
    )
    ProfileModeration.setFilters(
      list,
      Array.concat(ProfileModeration.filters(list), ProfileModeration.filters(media)),
    )
    ProfileModeration.setInforms(
      list,
      Array.concat(ProfileModeration.informs(list), ProfileModeration.informs(media)),
    )
    list
  }, [moderation])

let size = value => Style.Object(
  dict{"width": JsValue.toUnknown(value), "height": JsValue.toUnknown(value)},
)

let white = Style.Object(dict{"color": JsValue.toUnknown("white")})

let resetAlignment = Style.Object(
  dict{
    "alignItems": JsValue.toUnknown(Nullable.undefined),
    "justifyContent": JsValue.toUnknown(Nullable.undefined),
  },
)

let frameStyle = (kind, theme: RescriptUi.theme, black, placeholder) => {
  let dimensions = Style.Object(
    dict{
      "backgroundColor": JsValue.toUnknown(black),
      "aspectRatio": JsValue.toUnknown(9. / 16.),
    },
  )
  let styles = switch kind {
  | Full => [RescriptUi.roundedMd, RescriptUi.overflowHidden, dimensions]
  | Compact => [
      RescriptUi.roundedXl,
      RescriptUi.overflowHidden,
      RescriptUi.border,
      Style.Object(theme.atoms.border_contrast_low),
      dimensions,
    ]
  }
  Style.Array(placeholder ? styles : Array.concat([RescriptUi.justifyCenter], styles))
}

let thumbnailImage = (thumbnail, pressed, blurred) => {
  let style = Style.Array([
    RescriptUi.wFull,
    RescriptUi.hFull,
    Style.Object(dict{"opacity": JsValue.toUnknown(pressed ? 0.8 : 1.)}),
  ])
  let source: ExpoImage.Thumbnail.source = {uri: thumbnail}
  if blurred {
    <ExpoImage.Thumbnail source style accessibilityIgnoresInvertColors=true blurRadius=100. />
  } else {
    <ExpoImage.Thumbnail source style accessibilityIgnoresInvertColors=true />
  }
}

let icon = (component, size) =>
  React.jsx(component, dict{"size": JsValue.toUnknown(size), "fill": JsValue.toUnknown("white")})

let hiddenOverlay = (kind, theme: RescriptUi.theme, translate) => {
  let base = [
    RescriptUi.absolute,
    RescriptUi.inset0,
    RescriptUi.justifyCenter,
    RescriptUi.alignCenter,
  ]
  let shade = Style.Object(
    dict{"backgroundColor": JsValue.toUnknown("black"), "opacity": JsValue.toUnknown(0.2)},
  )
  let shadeStyles = switch kind {
  | Full => Array.concat(base, [shade])
  | Compact =>
    Array.concat(base, [RescriptUi.border, Style.Object(theme.atoms.border_contrast_low), shade])
  }
  <NativeView style={Style.Array(base)}>
    <NativeView style={Style.Array(shadeStyles)} />
    <NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapXs])}>
      {icon(SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded", "lg")}
      <RescriptUi.Text style={Style.Array([RescriptUi.textSm, white])}>
        {React.string(translate(Lingui.msgTag`Hidden`))}
      </RescriptUi.Text>
    </NativeView>
  </NativeView>
}

let authorAvatar = (author, dimension) =>
  <NativeView style={Style.Array([RescriptUi.relative, RescriptUi.roundedFull, size(dimension)])}>
    <UserAvatar
      kind=#user
      size=dimension
      avatar=?{ReactElements.optionalNullProp(ProfileModeration.avatar(author))}
    />
    <MediaInsetBorder />
  </NativeView>

let authorRow = (author, theme: RescriptUi.theme) =>
  <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapXs, RescriptUi.alignCenter])}>
    {authorAvatar(author, 20.)}
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.textSm,
        RescriptUi.leadingTight,
        Style.Object(theme.atoms.text_contrast_medium),
      ])}
      numberOfLines=1.
    >
      {React.string(Handles.sanitizeHandle(ProfileModeration.handle(author), Some("@"), None))}
    </RescriptUi.Text>
  </NativeView>

module TextPlaceholder = {
  @react.component
  let make = (~author=?) => {
    let theme = RescriptUi.useTheme()
    let gray = Style.Object(RescriptUi.bgContrast50(theme.atoms))
    <NativeView style={Style.Array([RescriptUi.flex1])}>
      <NativeView
        style={Style.Array([
          RescriptUi.prXs,
          Style.Object(dict{"paddingTop": JsValue.toUnknown(8), "gap": JsValue.toUnknown(6)}),
        ])}
      >
        <NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.roundedXs,
            gray,
            Style.Object(dict{"height": JsValue.toUnknown(14)}),
          ])}
        />
        <NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.roundedXs,
            gray,
            Style.Object(dict{"height": JsValue.toUnknown(14), "width": JsValue.toUnknown("70%")}),
          ])}
        />
        {switch author {
        | Some(author) => authorRow(author, theme)
        | None =>
          <NativeView
            style={Style.Array([RescriptUi.flexRow, RescriptUi.gapXs, RescriptUi.alignCenter])}
          >
            <NativeView style={Style.Array([RescriptUi.roundedFull, gray, size(20.)])} />
            <NativeView
              style={Style.Array([
                RescriptUi.roundedXs,
                Style.Object(theme.atoms.bg_contrast_25),
                Style.Object(
                  dict{"height": JsValue.toUnknown(12), "width": JsValue.toUnknown("75%")},
                ),
              ])}
            />
          </NativeView>
        }}
      </NativeView>
    </NativeView>
  }
}

let count = (component, i18n, count) =>
  <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}>
    {icon(component, "sm")}
    <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.fontSemiBold, white])}>
      {React.string(Format.formatCount(i18n, count))}
    </RescriptUi.Text>
  </NativeView>

let fullCounts = (black, i18n, likeCount, repostCount) =>
  <NativeView style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}>
    <NativeView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.inset0,
        RescriptUi.pt2xl,
        Style.Object(dict{"top": JsValue.toUnknown("auto")}),
      ])}
    >
      <ExpoLinearGradient.Background
        colors={[black, "rgba(0, 0, 0, 0)"]}
        locations={[0.02, 1.]}
        start={{x: 0., y: 1.}}
        end={{x: 0., y: 0.}}
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.inset0,
          Style.Object(dict{"opacity": JsValue.toUnknown(0.9)}),
        ])}
      />
      <NativeView
        style={Style.Array([
          RescriptUi.relative,
          RescriptUi.z10,
          RescriptUi.pMd,
          RescriptUi.flexRow,
          RescriptUi.gapMd,
        ])}
      >
        {if likeCount > 0. {
          count(SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded", i18n, likeCount)
        } else {
          ReactElements.falseNode
        }}
        {if repostCount > 0. {
          count(SvgIconRepost.\"Repost_Stroke2_Corner2_Rounded", i18n, repostCount)
        } else {
          ReactElements.falseNode
        }}
      </NativeView>
    </NativeView>
  </NativeView>

let route = (sourceContext, post): Link.route => {
  screen: #VideoFeed,
  params: ObjectSpread.copyUpdate(sourceContext, () => {"initialPostUri": Post.uri(post)}),
}

module Full = {
  @react.componentWithProps
  let make = ({post, sourceContext, moderation, ?onInteract}: props) => {
    let theme = RescriptUi.useTheme()
    let {translate, i18n} = Lingui.useLingui()
    let embed = Post.embed(post)
    let {state: pressed, onIn, onOut} = UseInteractionState.useInteractionState()
    let listModUi = ProfileModeration.ui(moderation, "contentList")
    let mergedModui = useMergedModeration(moderation)
    switch LexiconBindings.asType(LexiconBindings.videoView, embed) {
    | Nullable.Value(embed) =>
      let author = PostModeration.author(post)
      let text = switch LexiconBindings.asType(PostPresentationUi.postSchema, Post.record(post)) {
      | Nullable.Value(record) => record.text
      | _ => ""
      }
      let likeCount = Post.likeCount(post)->Nullable.toOption->Option.getOr(0.)
      let repostCount = Post.repostCount(post)->Nullable.toOption->Option.getOr(0.)
      let thumbnail = LexiconBindings.viewThumbnail(embed)
      let black = blackColor(theme)
      let textAndAuthor =
        <NativeView
          style={Style.Array([
            RescriptUi.prXs,
            Style.Object(dict{"paddingTop": JsValue.toUnknown(6), "gap": JsValue.toUnknown(4)}),
          ])}
        >
          {if text !== "" {
            <RescriptUi.Text
              style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}
              numberOfLines=2.
              emoji=true
            >
              {React.string(text)}
            </RescriptUi.Text>
          } else {
            React.string("")
          }}
          {authorRow(author, theme)}
        </NativeView>
      <Link
        accessibilityHint={translate(Lingui.msgTag`Views video in immersive mode`)}
        label={translate(
          Lingui.msgTag`Video from ${Lingui.Text(ProfileModeration.handle(author))}: ${Lingui.Text(
            text,
          )}`,
        )}
        to={route(sourceContext, post)}
        onPress={() => onInteract->Option.forEach(callback => callback()->ignore)}
        onPressIn=onIn
        onPressOut=onOut
        style={Style.Array([RescriptUi.flexCol, resetAlignment])}
      >
        <HiderOuter modui={Nullable.make(mergedModui)}>
          <HiderMask>
            <NativeView style={frameStyle(Full, theme, black, false)}>
              {thumbnailImage(thumbnail, pressed, true)}
              <MediaInsetBorder />
              {hiddenOverlay(Full, theme, translate)}
            </NativeView>
            {if ProfileModeration.blur(listModUi) {
              <TextPlaceholder author />
            } else {
              textAndAuthor
            }}
          </HiderMask>
          <HiderContent>
            <NativeView style={frameStyle(Full, theme, black, false)}>
              {thumbnailImage(thumbnail, pressed, false)}
              <MediaInsetBorder />
              {fullCounts(black, i18n, likeCount, repostCount)}
            </NativeView>
            {textAndAuthor}
          </HiderContent>
        </HiderOuter>
      </Link>
    | _ => React.null
    }
  }
}

module Placeholder = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    <NativeView style={Style.Array([RescriptUi.flex1])}>
      <NativeView style={frameStyle(Full, theme, blackColor(theme), true)}>
        <MediaInsetBorder />
      </NativeView>
      <TextPlaceholder />
    </NativeView>
  }
}

module Compact = {
  @react.componentWithProps
  let make = ({post, sourceContext, moderation, ?onInteract}: props) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let embed = Post.embed(post)
    let {state: pressed, onIn, onOut} = UseInteractionState.useInteractionState()
    let mergedModui = useMergedModeration(moderation)
    switch LexiconBindings.asType(LexiconBindings.videoView, embed) {
    | Nullable.Value(embed) =>
      let thumbnail = LexiconBindings.viewThumbnail(embed)
      let black = blackColor(theme)
      let shadow = Style.Object(RescriptUi.shadowMd(theme.atoms))
      <Link
        label={translate(Lingui.msgTag`View video`)}
        to={route(sourceContext, post)}
        onPress={() => onInteract->Option.forEach(callback => callback()->ignore)}
        onPressIn=onIn
        onPressOut=onOut
        style={Style.Array([RescriptUi.flexCol, RescriptUi.roundedXl, shadow, resetAlignment])}
      >
        <HiderOuter modui={Nullable.make(mergedModui)}>
          <HiderMask>
            <NativeView style={frameStyle(Compact, theme, black, false)}>
              {thumbnailImage(thumbnail, pressed, true)}
              <MediaInsetBorder />
              {hiddenOverlay(Compact, theme, translate)}
            </NativeView>
          </HiderMask>
          <HiderContent>
            <NativeView style={frameStyle(Compact, theme, black, false)}>
              {thumbnailImage(thumbnail, pressed, false)}
              <MediaInsetBorder />
              <NativeView style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, shadow])}>
                <NativeView
                  style={Style.Array([
                    RescriptUi.absolute,
                    RescriptUi.inset0,
                    RescriptUi.pSm,
                    Style.Object(dict{"bottom": JsValue.toUnknown("auto")}),
                  ])}
                >
                  {authorAvatar(PostModeration.author(post), 24.)}
                </NativeView>
              </NativeView>
            </NativeView>
          </HiderContent>
        </HiderOuter>
      </Link>
    | _ => React.null
    }
  }
}

module CompactPlaceholder = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([RescriptUi.flex1, Style.Object(RescriptUi.shadowMd(theme.atoms))])}
    >
      <NativeView style={frameStyle(Compact, theme, blackColor(theme), true)}>
        <MediaInsetBorder />
      </NativeView>
    </NativeView>
  }
}
