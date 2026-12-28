module Style = NativeStyle

type recommenders = AtmosphereContent.recommenders

let actionRowPadding = Style.Array([RescriptUi.pxLg, RescriptUi.pyMd])
let compactActionRowPadding = Style.Array([RescriptUi.pxLg, RescriptUi.ptSm, RescriptUi.pbMd])
let thumbnailSize = 96.0
@module("#/lib/constants") external cardAspectRatio: float = "CARD_ASPECT_RATIO"
let bannerAspectRatio = cardAspectRatio * 2.0

@get
external publisher: AtmosphereContent.articleView => AtmosphereContent.publicationView = "publisher"

@inline(never)
let publisherByline = (l, view, handle) =>
  l(
    Lingui.msg({
      message: `${publisher(view).title} by ${handle}`,
      comment: "Screen reader text for the publication an article is from, then its author, e.g. “Field Notes by @alice.com”.",
    }),
  )

@inline(never)
let fallbackLabel = (l, view) =>
  l(
    Lingui.msgTag`Open link to ${Lingui.Text(
      UrlHelpers.toNiceDomain(AtmosphereContent.articleUri(view)),
    )}`,
  )

module PublicationHeader = {
  @react.component
  let make = (~publication, ~publicationAuthor, ~author) => {
    let theme = RescriptUi.useTheme()
    let handle =
      author->Option.map(author =>
        Handles.sanitizeHandle(ProfileModeration.handle(author), Some("@"), None)
      )
    let name =
      <RescriptUi.Text
        testID="documentPublication"
        style={Style.Array([
          RescriptUi.textSm,
          RescriptUi.fontBold,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text),
        ])}
      >
        {React.string(publication.PublicationUtils.title)}
      </RescriptUi.Text>
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}>
      <PublicationIcon view=publication size=20.0 author={Nullable.fromOption(publicationAuthor)} />
      <RescriptUi.Text
        numberOfLines=1.0
        style={Style.Array([
          RescriptUi.flexShrink,
          RescriptUi.textSm,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {switch handle {
        | Some(handle) if handle !== "" =>
          let descriptor = Lingui.msg({
            message: Lingui.macroElementTemplate`${Lingui.Element(name)} by <0>${Lingui.Element(
              React.string(handle),
            )}</0>`,
            comment: "The publication an article is from, then its author, e.g. “Field Notes by @alice.com”.",
          })
          Lingui.transWithComponents(
            descriptor,
            dict{"0": <RescriptUi.Text testID="documentAuthor">{React.null}</RescriptUi.Text>},
          )
        | _ => name
        }}
      </RescriptUi.Text>
    </NativeView>
  }
}

module AuthorHeader = {
  @react.component
  let make = (~author) => {
    let theme = RescriptUi.useTheme()
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let moderation =
      moderationOpts->Option.map(opts =>
        ProfileModeration.moderate(author, opts)->ProfileModeration.ui("avatar")
      )
    let name = AtmosphereContent.getProfileName(author, moderationOpts)
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}>
      <AtmosphereCardUi.Avatar
        kind=#user size=20.0 avatar={ProfileModeration.avatar(author)} moderation
      />
      <RescriptUi.Text
        testID="documentAuthorName"
        numberOfLines=1.0
        style={Style.Array([
          RescriptUi.flexShrink,
          RescriptUi.textSm,
          RescriptUi.fontBold,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text),
        ])}
      >
        {React.string(name)}
      </RescriptUi.Text>
    </NativeView>
  }
}

module DocumentMenu = {
  @react.component
  let make = (~view, ~author) => {
    let subscribe = UsePublicationSubscribeMenuItem.usePublicationSubscribeMenuItem(
      AtmosphereContent.articlePublisher(view),
    )
    <AtmosphereCardMenu
      kind=#article
      variant=#ghost
      item={{
        uri: AtmosphereContent.articleUri(view),
        associatedRefs: AtmosphereContent.articleRefs(view),
        providerId: ?AtmosphereContent.articleProviderId(view),
      }}
      reportableTypes={[AtmosphereRecordIdentity.collectionForKind(#article)]}
      ?author
    >
      {switch subscribe {
      | Some({label, icon, onPress}) =>
        <ConvoUi.Item testID="documentSubscribe" label onPress>
          <ConvoUi.ItemText>{React.string(label)}</ConvoUi.ItemText>
          <AtmosphereCardUi.MenuIcon icon position=#right />
        </ConvoUi.Item>
      | None => ReactElements.undefined
      }}
    </AtmosphereCardMenu>
  }

  // Original React Compiler caches this child across card hover changes.
  let make = React.memo(make)
}

@react.component
let make = (
  ~view: AtmosphereContent.articleView,
  ~variant=#default,
  ~recommenders: option<recommenders>=?,
  ~enableAuthorBylineFallback=false,
  ~onPressCallback=?,
  ~onShareCallback=?,
  ~style=?,
) => {
  let {translate: l} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let haptics = AtmosphereCardUi.useHaptics()
  let moderationOpts = ListQueryContext.useModerationOptsOption()
  let {hovered, hoverProps} = UseCardHover.useCardHover()
  let borderColor = Style.Object(
    hovered ? theme.atoms.border_contrast_medium : theme.atoms.border_contrast_low,
  )
  let author = AtmosphereContent.getAssociatedProfile(AtmosphereContent.articleProfiles(view))
  let articleImage = AtmosphereContent.articleImage(view)
  let banner = switch (articleImage, author, moderationOpts) {
  | (None | Some(""), Some(author), Some(opts))
    if !(
      ProfileModeration.ui(
        ProfileModeration.moderate(author, opts),
        "banner",
      )->ProfileModeration.blur
    ) =>
    AtmosphereContent.getProfileBanner(author)
  | _ => None
  }
  let image = articleImage->Option.orElse(banner)
  let compact = variant === #compact
  let thumbnail = compact ? articleImage : None
  let publication = AtmosphereContent.articlePublisher(view)
  let publicationAuthor = publication->Option.flatMap(publication =>
    switch AtmosphereContent.getPublicationAuthor(publication) {
    | Some(author) => Some(author)
    | None => AtmosphereContent.getArticlePublicationAuthor(view)
    }
  )
  let bylineAuthor = enableAuthorBylineFallback ? author : None
  let handle =
    author->Option.map(author =>
      Handles.sanitizeHandle(ProfileModeration.handle(author), Some("@"), None)
    )
  let title = AtmosphereContent.articleTitle(view)
  let description = AtmosphereContent.articleDescription(view)
  let trimmed = String.trim(description)
  let uri = AtmosphereContent.articleUri(view)
  let byline = switch (publication, handle) {
  | (Some(_), Some(handle)) if handle !== "" => publisherByline(l, view, handle)
  | (Some(publication), _) => publication.title
  | (None, _) =>
    bylineAuthor->Option.mapOr("", author =>
      AtmosphereContent.getProfileName(author, moderationOpts)
    )
  }
  let label =
    [title === "" ? fallbackLabel(l, view) : title, byline, trimmed]
    ->Array.filter(x => x !== "")
    ->Array.join(", ")
  let padding = compact ? compactActionRowPadding : actionRowPadding
  let hasThumbnail = thumbnail->Option.mapOr(false, x => x !== "")
  <NativeView
    testID="document"
    onPointerEnter=?{hoverProps->Option.map(p => p.onPointerEnter)}
    onPointerLeave=?{hoverProps->Option.map(p => p.onPointerLeave)}
    style={Style.Array([
      RescriptUi.wFull,
      RescriptUi.overflowHidden,
      RescriptUi.roundedLg,
      RescriptUi.border,
      Style.Object(theme.atoms.bg),
      borderColor,
      style->Option.getOr(Style.Undefined),
    ])}
  >
    <CardBackgroundTint />
    <AtmosphereCardUi.Link
      testID="documentLink"
      to=uri
      shouldProxy=true
      label
      accessibilityHint=""
      onPress={() => {
        AtmosphereCardUi.tap(haptics)
        onPressCallback->Option.forEach(f => f())
      }}
      onLongPress=?{AppEnv.isNative
        ? Some(
            () => {
              AtmosphereCardUi.longPress(haptics)
              onShareCallback->Option.forEach(f => f())
              Sharing.shareUrl(uri)->ignore
            },
          )
        : None}
      style={compact
        ? RescriptUi.flexRow
        : Style.Array([RescriptUi.flexCol, RescriptUi.alignStretch])}
    >
      <NativeView style={compact ? RescriptUi.flex1 : Style.False}>
        {switch image {
        | Some(image) if !compact && image !== "" =>
          <NativeView
            testID="documentImage"
            style={Style.Array([
              RescriptUi.wFull,
              JsValue.isTruthy(banner)
                ? Style.Object(dict{"aspectRatio": JsValue.toUnknown(bannerAspectRatio)})
                : RescriptUi.aspectCard,
              RescriptUi.borderB,
              Style.Object(theme.atoms.bg_contrast_25),
              borderColor,
            ])}
          >
            <ExpoImage.LazyThumbnail
              source={{uri: image}}
              contentFit=#cover
              accessibilityIgnoresInvertColors=true
              loading=#lazy
              useAppleWebpCodec=true
              style={Style.Array([RescriptUi.wFull, RescriptUi.hFull])}
            />
          </NativeView>
        | _ => ReactElements.falseNode
        }}
        {if (
          Option.isSome(publication) ||
          Option.isSome(bylineAuthor) ||
          title !== "" ||
          trimmed !== ""
        ) {
          <NativeView
            style={compact
              ? Style.Array([RescriptUi.gapXs, RescriptUi.pxLg, RescriptUi.ptMd])
              : Style.Array([RescriptUi.gapSm, RescriptUi.pxLg, RescriptUi.ptLg])}
          >
            {switch (publication, bylineAuthor) {
            | (Some(publication), _) => <PublicationHeader publication publicationAuthor author />
            | (None, Some(author)) => <AuthorHeader author />
            | _ => ReactElements.undefined
            }}
            {title !== ""
              ? <RescriptUi.Text
                  testID="documentTitle"
                  numberOfLines={compact ? 2.0 : 3.0}
                  style={Style.Array([
                    compact
                      ? Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])
                      : Style.Array([RescriptUi.text2xl, RescriptUi.leadingTight]),
                    RescriptUi.fontBold,
                    Style.Object(theme.atoms.text),
                  ])}
                >
                  {React.string(title)}
                </RescriptUi.Text>
              : ReactElements.falseNode}
            {!compact && trimmed !== ""
              ? <RescriptUi.Text
                  numberOfLines=3.0
                  style={Style.Array([
                    RescriptUi.textSm,
                    RescriptUi.leadingSnug,
                    Style.Object(theme.atoms.text_contrast_high),
                  ])}
                >
                  {React.string(description)}
                </RescriptUi.Text>
              : ReactElements.falseNode}
          </NativeView>
        } else {
          ReactElements.falseNode
        }}
        <ActionButton.Spacer style=padding />
      </NativeView>
      {switch thumbnail {
      | Some(thumbnail) if thumbnail !== "" =>
        <NativeView
          testID="documentThumbnail"
          style={Style.Array([
            RescriptUi.mtMd,
            RescriptUi.mrMd,
            RescriptUi.mbMd,
            RescriptUi.roundedMd,
            RescriptUi.overflowHidden,
            Style.Object(theme.atoms.bg_contrast_25),
            Style.Object(
              dict{
                "width": JsValue.toUnknown(thumbnailSize),
                "height": JsValue.toUnknown(thumbnailSize),
              },
            ),
          ])}
        >
          <ExpoImage.LazyThumbnail
            source={{uri: thumbnail}}
            contentFit=#cover
            accessibilityIgnoresInvertColors=true
            loading=#lazy
            useAppleWebpCodec=true
            style={Style.Array([RescriptUi.wFull, RescriptUi.hFull])}
          />
        </NativeView>
      | _ => ReactElements.falseNode
      }}
    </AtmosphereCardUi.Link>
    <ActionButton.RowView style=padding>
      {React.jsx(
        LikeButton.make,
        LikeButton.Recommend({
          view,
          testID: "documentRecommend",
          leadingProfiles: ?(recommenders->Option.map(r => r.actors)),
        }),
      )}
      <AtmosphereShareMenu item={{uri: uri}} />
      {if compact {
        <NativeView style={hasThumbnail ? Style.False : RescriptUi.mlAuto}>
          <DocumentMenu view author />
        </NativeView>
      } else {
        <NativeView
          style={Style.Array([
            RescriptUi.mlAuto,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapSm,
          ])}
        >
          <AppName.ActionRow providerId=?{AtmosphereContent.articleProviderId(view)} />
          <DocumentMenu view author />
        </NativeView>
      }}
    </ActionButton.RowView>
  </NativeView>
}

let \"Document" = make
