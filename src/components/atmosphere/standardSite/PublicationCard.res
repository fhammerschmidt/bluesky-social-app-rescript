module Style = NativeStyle

type colors = {background: string, border: string, text: string, subtle: string}
type subscribers = {profiles: array<ProfileModeration.view>, summary: string}

@inline(never)
let subscriberSummary = (l, i18n, count) =>
  l(
    Lingui.msg({
      message: Lingui.pluralText(
        count,
        {
          one: `${Format.formatCount(i18n, count)} subscriber`,
          other: `${Format.formatCount(i18n, count)} subscribers`,
        },
      ),
      comment: "Number of people subscribed to a publication.",
    }),
  )

@inline(never)
let knownSubscriberSummary = (l, i18n, knownCount) =>
  l(
    Lingui.msg({
      message: Lingui.pluralText(
        knownCount,
        {
          one: `${Format.formatCount(i18n, knownCount)} you follow`,
          other: `${Format.formatCount(i18n, knownCount)} you follow`,
        },
      ),
      comment: "How many of a publication’s subscribers the viewer follows, after the number of subscribers, e.g. “31 subscribers · 2 you follow”.",
    }),
  )

@inline(never)
let openLabel = (l, view: AtmosphereContent.publicationView) =>
  l(Lingui.msgTag`View ${Lingui.Text(view.title)}`)

@inline(never)
let bylineLabel = (l, handle) =>
  l(
    Lingui.msg({
      message: `by ${handle}`,
      comment: "Under the name of a publication: who writes it, e.g. “by @alice.com”.",
    }),
  )

let useSubscribers = view => {
  let {translate: l, i18n} = Lingui.useLingui()
  let moderationOpts = ListQueryContext.useModerationOptsOption()
  let currentAccount = BadgeUi.currentAccount(BadgeUi.useSession())
  let did = currentAccount->Option.map(account => account.did)
  let count = UseAtmosphereLike.useAtmosphereLikeCount(
    UseAtmosphereLike.toSubscribableView(view),
    #subscribe,
  )
  let viewer = AtmosphereContent.publicationSubscriberViewer(view)
  let knownCount =
    viewer->Option.flatMap(v => v.knownSubscriberCount->Nullable.toOption)->Option.getOr(0.0)
  let known = viewer->Option.flatMap(v => v.knownSubscribers->Nullable.toOption)->Option.getOr([])
  let profiles =
    (
      Array.length(known) > 0
        ? known
        : AtmosphereContent.publicationSubscribers(view)->Option.getOr([])
    )
    ->Array.filter(profile =>
      Some(ProfileModeration.did(profile)) !== did &&
        switch moderationOpts {
        | Some(opts) => !AtmosphereModeration.isActorHidden(profile, opts)
        | None => false
        }
    )
    ->Array.slice(~start=0, ~end=3)
  let summary =
    [
      count > 0.0 ? subscriberSummary(l, i18n, count) : "",
      knownCount > 0.0 ? knownSubscriberSummary(l, i18n, knownCount) : "",
    ]
    ->Array.filter(x => x !== "")
    ->Array.join(" · ")
  {profiles, summary}
}

module Subscribers = {
  @react.component
  let make = (~profiles, ~summary, ~color, ~ringColor) =>
    if summary === "" && Array.length(profiles) === 0 {
      React.null
    } else {
      <NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}
      >
        {Array.length(profiles) > 0
          ? <NativeView accessible=false pointerEvents=#none>
              <AvatarStack profiles size=20.0 overlap=6.0 backgroundColor=ringColor />
            </NativeView>
          : ReactElements.falseNode}
        <RescriptUi.Text
          numberOfLines=1.0
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(dict{"color": JsValue.toUnknown(color)}),
          ])}
        >
          {React.string(summary)}
        </RescriptUi.Text>
      </NativeView>
    }
}

module PublicationMenu = {
  @react.component
  let make = (~view, ~author, ~includeSubscribe=false) => {
    let subscribe = UsePublicationSubscribeMenuItem.usePublicationSubscribeMenuItem(
      includeSubscribe ? Some(view) : None,
    )
    <AtmosphereCardMenu
      variant=#ghost
      kind=#publication
      item={{
        uri: AtmosphereContent.publicationUri(view),
        associatedRefs: AtmosphereContent.publicationRefs(view),
        providerId: ?AtmosphereContent.publicationProviderId(view),
      }}
      reportableTypes={[AtmosphereRecordIdentity.collectionForKind(#publication)]}
      ?author
    >
      {switch subscribe {
      | Some({label, icon, onPress}) =>
        <ConvoUi.Item testID="publicationSubscribeMenuItem" label onPress>
          <ConvoUi.ItemText>{React.string(label)}</ConvoUi.ItemText>
          <AtmosphereCardUi.MenuIcon icon position=#right />
        </ConvoUi.Item>
      | None => ReactElements.undefined
      }}
    </AtmosphereCardMenu>
  }

  // The original default card caches this child; the compact branch does not.
  module Stable = {
    let make = React.memo(make)
  }
}

module SubscribeButton = {
  @react.component
  let make = (~view, ~cardTheme) => {
    let {translate: l} = Lingui.useLingui()
    let {canLike, isLiked: isSubscribed, toggle} = UseAtmosphereLike.useAtmosphereLike(
      UseAtmosphereLike.toSubscribableView(view),
      #subscribe,
      #card,
      {subject: Some(AtmosphereWelcomeState.Subscribe({view: view}))},
    )
    if !canLike {
      React.null
    } else {
      <ActionButton.RootView
        testID="publicationSubscribe"
        label={isSubscribed
          ? l(
              Lingui.msg({
                message: "Unsubscribe",
                comment: "Button that unsubscribes from a publication",
              }),
            )
          : l(
              Lingui.msg({
                message: "Subscribe",
                comment: "Button that subscribes to a publication",
              }),
            )}
        active=isSubscribed
        colors=?{cardTheme->Option.map((theme: PublicationUtils.cardTheme) => {
          ActionButton.color: theme.accentForeground,
          backgroundColor: theme.accent,
        })}
        onPress={_ => toggle()}
      >
        <ActionButton.IconView
          icon={isSubscribed
            ? SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"
            : SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"}
        />
        <ActionButton.Label>
          {isSubscribed
            ? Lingui.trans(
                Lingui.msg({
                  message: "Subscribed",
                  comment: "On a button, once the viewer has subscribed to a publication",
                }),
              )
            : Lingui.trans(
                Lingui.msg({
                  message: "Subscribe",
                  comment: "Button that subscribes to a publication",
                }),
              )}
        </ActionButton.Label>
      </ActionButton.RootView>
    }
  }

  // The original default card caches this child; the compact branch does not.
  module Stable = {
    let make = React.memo(make)
  }
}

module Card = {
  @react.component
  let make = (
    ~view: AtmosphereContent.publicationView,
    ~variant,
    ~cardTheme: option<PublicationUtils.cardTheme>,
    ~forceMobileLayout,
    ~preview,
    ~onPressCallback,
    ~onShareCallback,
    ~style,
    ~focusProps: option<GenericGallery.itemFocusProps>,
  ) => {
    let theme = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let haptics = AtmosphereCardUi.useHaptics()
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let author = AtmosphereContent.getPublicationAuthor(view)
    let {profiles, summary} = useSubscribers(view)
    let uri = AtmosphereContent.publicationUri(view)
    let domain = UrlHelpers.toNiceDomain(uri)
    let {gtMobile} = RescriptUi.useBreakpoints()
    let wide = gtMobile && !forceMobileLayout
    let {hovered, hoverProps} = UseCardHover.useCardHover()
    let cursorStyle = GenericGallery.useItemCursorStyle()
    let cardBackgroundColor = CardBackgroundTint.useCardBackgroundColor()
    let colors = switch cardTheme {
    | Some(cardTheme) => {
        background: cardTheme.background,
        border: RescriptUi.alpha(cardTheme.foreground, hovered ? 0.3 : 0.15),
        text: cardTheme.foreground,
        subtle: RescriptUi.alpha(cardTheme.foreground, 0.65),
      }
    | None => {
        background: cardBackgroundColor,
        border: RescriptUi.borderColor(
          hovered ? theme.atoms.border_contrast_medium : theme.atoms.border_contrast_low,
        ),
        text: RescriptUi.color(theme.atoms.text),
        subtle: RescriptUi.color(theme.atoms.text_contrast_medium),
      }
    }
    let banner = switch (author, moderationOpts) {
    | (Some(author), Some(opts))
      if !(
        ProfileModeration.moderate(author, opts)
        ->ProfileModeration.ui("banner")
        ->ProfileModeration.blur
      ) =>
      AtmosphereContent.getProfileBanner(author)
    | _ => None
    }
    let description = AtmosphereContent.publicationDescription(view)->Option.getOr("")
    let title = view.title
    let label =
      [
        title !== "" ? openLabel(l, view) : l(Lingui.msgTag`View publication`),
        domain,
        String.trim(description),
        summary,
      ]
      ->Array.filter(x => x !== "")
      ->Array.join(", ")
    let onPress = () => {
      AtmosphereCardUi.tap(haptics)
      onPressCallback->Option.forEach(f => f())
    }
    let onLongPress = AppEnv.isNative
      ? Some(
          () => {
            AtmosphereCardUi.longPress(haptics)
            onShareCallback->Option.forEach(f => f())
            Sharing.shareUrl(uri)->ignore
          },
        )
      : None
    let cardStyle = Style.Array([
      RescriptUi.wFull,
      RescriptUi.overflowHidden,
      RescriptUi.roundedLg,
      RescriptUi.border,
      cardTheme->Option.mapOr(Style.Object(theme.atoms.bg), cardTheme => Style.Object(
        dict{"backgroundColor": JsValue.toUnknown(cardTheme.background)},
      )),
      Style.Object(dict{"borderColor": JsValue.toUnknown(colors.border)}),
      preview ? RescriptUi.pointerEventsNone : Style.False,
    ])
    let ref = focusProps->Option.map(p => p.focusRef)
    let tabIndex = focusProps->Option.flatMap(p => p.tabIndex)
    let onFocus = focusProps->Option.map(p => p.onFocus)
    let onPointerEnter = hoverProps->Option.map(p => p.onPointerEnter)
    let onPointerLeave = hoverProps->Option.map(p => p.onPointerLeave)
    let textColor = Style.Object(dict{"color": JsValue.toUnknown(colors.text)})
    let subtleColor = Style.Object(dict{"color": JsValue.toUnknown(colors.subtle)})
    let style = style->Option.getOr(Style.Undefined)
    if variant === #compact {
      let handle =
        author->Option.map(author =>
          Handles.sanitizeHandle(ProfileModeration.handle(author), Some("@"), None)
        )
      let byline =
        [handle->Option.mapOr("", handle => handle !== "" ? bylineLabel(l, handle) : ""), summary]
        ->Array.filter(x => x !== "")
        ->Array.join(" · ")
      <NativeView
        testID="publicationCard"
        ?onPointerEnter
        ?onPointerLeave
        style={Style.Array([cardStyle, RescriptUi.flexRow, RescriptUi.alignCenter, style])}
      >
        {Option.isNone(cardTheme) ? <CardBackgroundTint /> : ReactElements.falseNode}
        <AtmosphereCardUi.Link
          testID="publicationLink"
          ?ref
          ?tabIndex
          to=uri
          shouldProxy=true
          label
          accessibilityHint=""
          onPress
          ?onLongPress
          ?onFocus
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.justifyStart,
            RescriptUi.gapMd,
            RescriptUi.pyMd,
            RescriptUi.plLg,
            cursorStyle,
          ])}
        >
          <PublicationIcon view size=40.0 author={Nullable.fromOption(author)} />
          <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
            <RescriptUi.Text
              testID="publicationTitle"
              numberOfLines=1.0
              style={Style.Array([
                RescriptUi.textMd,
                RescriptUi.fontBold,
                RescriptUi.leadingSnug,
                textColor,
              ])}
            >
              {React.string(title)}
            </RescriptUi.Text>
            {byline !== ""
              ? <RescriptUi.Text
                  testID="publicationByline"
                  numberOfLines=1.0
                  style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug, subtleColor])}
                >
                  {React.string(byline)}
                </RescriptUi.Text>
              : ReactElements.falseNode}
          </NativeView>
        </AtmosphereCardUi.Link>
        {!preview
          ? <NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.gapSm,
                RescriptUi.plSm,
                RescriptUi.prLg,
              ])}
            >
              <PublicationMenu view author includeSubscribe={!wide} />
              {wide ? <SubscribeButton view cardTheme /> : ReactElements.falseNode}
            </NativeView>
          : ReactElements.falseNode}
      </NativeView>
    } else {
      <NativeView
        testID="publicationCard"
        ?onPointerEnter
        ?onPointerLeave
        style={Style.Array([cardStyle, style])}
      >
        {Option.isNone(cardTheme) ? <CardBackgroundTint /> : ReactElements.falseNode}
        <AtmosphereCardUi.Link
          testID="publicationLink"
          ?ref
          ?tabIndex
          to=uri
          shouldProxy=true
          label
          accessibilityHint=""
          onPress
          ?onLongPress
          ?onFocus
          style={Style.Array([
            RescriptUi.flexGrow,
            RescriptUi.flexCol,
            RescriptUi.alignStretch,
            RescriptUi.justifyStart,
            cursorStyle,
          ])}
        >
          {switch banner {
          | Some(banner) if banner !== "" =>
            <NativeView
              testID="publicationBanner"
              style={Style.Array([
                RescriptUi.wFull,
                RescriptUi.borderB,
                Style.Object(theme.atoms.bg_contrast_25),
                Style.Object(
                  dict{
                    "aspectRatio": JsValue.toUnknown(3.0),
                    "borderColor": JsValue.toUnknown(colors.border),
                  },
                ),
              ])}
            >
              <ExpoImage.LazyThumbnail
                source={{uri: banner}}
                contentFit=#cover
                accessibilityIgnoresInvertColors=true
                loading=#lazy
                style={Style.Array([RescriptUi.wFull, RescriptUi.hFull])}
              />
            </NativeView>
          | _ => ReactElements.falseNode
          }}
          <NativeView
            style={Style.Array([
              RescriptUi.gapMd,
              RescriptUi.pxLg,
              RescriptUi.ptLg,
              preview ? RescriptUi.pbLg : Style.False,
            ])}
          >
            <NativeView
              style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapMd])}
            >
              <PublicationIcon view size=56.0 author={Nullable.fromOption(author)} />
              <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
                <RescriptUi.Text
                  testID="publicationTitle"
                  numberOfLines=2.0
                  style={Style.Array([
                    RescriptUi.textXl,
                    RescriptUi.fontBold,
                    RescriptUi.leadingTight,
                    textColor,
                  ])}
                >
                  {React.string(title)}
                </RescriptUi.Text>
                <RescriptUi.Text
                  testID="publicationDomain"
                  numberOfLines=1.0
                  style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug, subtleColor])}
                >
                  {React.string(domain)}
                </RescriptUi.Text>
              </NativeView>
            </NativeView>
            {String.trim(description) !== ""
              ? <RescriptUi.Text
                  numberOfLines=3.0
                  style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug, textColor])}
                >
                  {React.string(description)}
                </RescriptUi.Text>
              : ReactElements.falseNode}
            {preview || !wide
              ? <Subscribers profiles summary color=colors.subtle ringColor=colors.background />
              : ReactElements.falseNode}
          </NativeView>
          {!preview
            ? <ActionButton.Spacer
                style={Style.Array([RescriptUi.pLg, RescriptUi.ptMd, RescriptUi.mtAuto])}
              />
            : ReactElements.falseNode}
        </AtmosphereCardUi.Link>
        {!preview
          ? <ActionButton.RowView
              style={Style.Array([RescriptUi.pLg, RescriptUi.ptMd, RescriptUi.gapSm])}
            >
              <SubscribeButton.Stable view cardTheme />
              <NativeView pointerEvents=#none style={Style.Array([RescriptUi.flex1])}>
                {wide
                  ? <Subscribers profiles summary color=colors.subtle ringColor=colors.background />
                  : ReactElements.falseNode}
              </NativeView>
              <AppName.ActionRow
                providerId=?{AtmosphereContent.publicationProviderId(view)} color=colors.subtle
              />
              <PublicationMenu.Stable view author />
            </ActionButton.RowView>
          : ReactElements.falseNode}
      </NativeView>
    }
  }
}

@react.component
let make = (
  ~view: AtmosphereContent.publicationView,
  ~variant=#default,
  ~themed=false,
  ~forceMobileLayout=false,
  ~preview=false,
  ~onPressCallback=?,
  ~onShareCallback=?,
  ~style=?,
  ~focusProps=?,
) => {
  let lightTheme = RescriptUi.useNamedTheme(#light)
  let darkTheme = RescriptUi.useNamedTheme(#dark)
  let cardTheme = themed ? PublicationUtils.getPublicationCardTheme(view) : None
  let themeName =
    cardTheme->Option.map(theme =>
      ColorGeneration.contrastRatioOption(
        theme.background,
        RescriptUi.color(lightTheme.atoms.text),
      )->Option.getOr(0.0) >
        ColorGeneration.contrastRatioOption(
          theme.background,
          RescriptUi.color(darkTheme.atoms.text),
        )->Option.getOr(0.0)
        ? #light
        : #dark
    )
  let card =
    <Card
      view
      variant
      cardTheme
      forceMobileLayout
      preview
      onPressCallback
      onShareCallback
      style
      focusProps
    />
  switch themeName {
  | Some(theme) => <RescriptUi.ThemeProvider theme>{card}</RescriptUi.ThemeProvider>
  | None => card
  }
}

let \"PublicationCard" = make
