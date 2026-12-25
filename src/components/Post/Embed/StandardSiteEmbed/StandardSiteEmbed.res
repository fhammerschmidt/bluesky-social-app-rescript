module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@module("#/env") external isNative: bool = "IS_NATIVE"

@module("#/lib/strings/time")
external niceDate: (Lingui.i18n, string, [#long], [#none]) => string = "niceDate"

@module("#/components/Link") external rawLink: React.component<dict<unknown>> = "Link"
@get external invertedText: RescriptUi.themeAtoms => RescriptUi.colorAtom = "text_inverted"
@get external readingTimeValue: StandardSiteEmbedView.t => float = "readingTime"
@module("#/alf") @scope(("atoms", "rounded_lg")) external roundedLgRadius: float = "borderRadius"

type props = {
  view: StandardSiteEmbedView.t,
  preview?: bool,
  onEmbedInteractionCallback?: unit => unit,
  style?: Style.t,
}

@get external styleValue: props => Style.t = "style"

let flagStyle = (flag, style) =>
  switch flag {
  | Some(true) => style
  | Some(false) => Style.False
  | None => Style.Undefined
  }

let publicationUrl = (view: StandardSiteEmbedView.t) =>
  switch view.source {
  | Nullable.Value(source) =>
    switch source.uri {
    | Nullable.Value(uri) if Bindings.JsValue.isTruthy(uri) => uri
    | _ => ""
    }
  | _ => ""
  }

let \"StandardSiteEmbed" = React.component((props: props) => {
  let {view, ?preview, ?onEmbedInteractionCallback} = props
  let style = styleValue(props)
  let ax = PostUi.useAnalytics()
  let {translate: l, i18n} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let haptics = ProfileLinkDialogUi.useHaptics()
  let niceUrl = UrlHelpers.toNiceDomain(view.uri)
  let imageUri = view.thumb
  let hasMedia = Bindings.JsValue.isTruthy(imageUri)
  let isStandard = StandardSiteEmbedUtils.isStandardSiteEmbed(view)
  let isStandardPublication = StandardSiteEmbedUtils.isStandardSitePublicationEmbed(view)
  let defaultTheme: StandardSitePublicationCard.themeColors = {
    custom: false,
    accent: RescriptUi.color(t.atoms.text),
    accentForeground: RescriptUi.color(invertedText(t.atoms)),
  }
  let themeColors: StandardSitePublicationCard.themeColors = switch StandardSiteThemeProvider.themedColors(
    view,
  ) {
  | Some((accent, accentForeground)) => {custom: true, accent, accentForeground}
  | None => defaultTheme
  }
  let {
    state: interacted,
    onIn: onInteract,
    onOut: onInteractOut,
  } = UseInteractionState.useInteractionState()
  let metric = (kind, url) => PostUi.metric(ax, kind, dict{"url": Bindings.JsValue.toUnknown(url)})
  let onPress = () => {
    haptics.tap()
    onEmbedInteractionCallback->Option.forEach(f => f())
    metric("embed:standardSite:article:press", view.uri)
  }
  let onLongPress = isNative
    ? Some(
        () => {
          if Bindings.JsValue.isTruthy(view.uri) {
            haptics.longPress()
            InviteLinkUi.shareUrl(view.uri)->ignore
            metric("embed:standardSite:article:longPress", view.uri)
          }
        },
      )
    : None
  let onPressPublication = () => {
    haptics.tap()
    onEmbedInteractionCallback->Option.forEach(f => f())
    metric("embed:standardSite:publication:press", publicationUrl(view))
  }
  let onLongPressPublication = isNative
    ? Some(
        () => {
          let uri = publicationUrl(view)
          if Bindings.JsValue.isTruthy(uri) {
            haptics.longPress()
            InviteLinkUi.shareUrl(uri)->ignore
            metric("embed:standardSite:publication:longPress", uri)
          }
        },
      )
    : None
  if Bindings.JsValue.isTruthy(isStandardPublication) {
    <StandardSitePublicationCard.Card
      preview=?preview
      view
      onPress=onPressPublication
      onLongPress=?onLongPressPublication
      style=?props.style
      themeColors
      onEmbedInteractionCallback=?onEmbedInteractionCallback
    />
  } else {
    let sourcePresent = Bindings.JsValue.isTruthy(view.source)
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flexCol,
        RescriptUi.roundedLg,
        RescriptUi.wFull,
        RescriptUi.border,
        Style.Object(
          interacted ? t.atoms->RescriptUi.borderContrastHigh : t.atoms.border_contrast_low,
        ),
        flagStyle(preview, RescriptUi.pointerEventsNone),
        style,
      ])}
    >
      {
        /* The article is an in-flow Link so iOS peek can lift it; the footer */
        /* has its own link and Subscribe button outside the article. */
      }
      {React.jsx(
        rawLink,
        dict{
          "peek": Bindings.JsValue.toUnknown(true),
          "shouldProxy": Bindings.JsValue.toUnknown(true),
          "to": Bindings.JsValue.toUnknown(view.uri),
          "label": Bindings.JsValue.toUnknown(
            Bindings.JsValue.isTruthy(view.title)
              ? view.title
              : l(Lingui.msgTag`Open link to ${Lingui.Text(niceUrl)}`),
          ),
          "onPress": Bindings.JsValue.toUnknown(onPress),
          "onLongPress": Bindings.JsValue.toUnknown(onLongPress),
          "style": Bindings.JsValue.toUnknown(Style.Array([RescriptUi.roundedLg])),
          ...RescriptUi.webProps(
            dict{
              "onMouseEnter": Bindings.JsValue.toUnknown(onInteract),
              "onMouseLeave": Bindings.JsValue.toUnknown(onInteractOut),
            },
          ),
          "onFocus": Bindings.JsValue.toUnknown(onInteract),
          "onBlur": Bindings.JsValue.toUnknown(onInteractOut),
          "children": Bindings.JsValue.toUnknown((interaction: RescriptUi.interaction) =>
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.wFull,
                RescriptUi.overflowHidden,
                // The outer container cannot clip the peek lift. Round each half.
                Style.Object(
                  dict{
                    "borderTopLeftRadius": Bindings.JsValue.toUnknown(roundedLgRadius),
                    "borderTopRightRadius": Bindings.JsValue.toUnknown(roundedLgRadius),
                  },
                ),
                !sourcePresent
                  ? Style.Object(
                      dict{
                        "borderBottomLeftRadius": Bindings.JsValue.toUnknown(roundedLgRadius),
                        "borderBottomRightRadius": Bindings.JsValue.toUnknown(roundedLgRadius),
                      },
                    )
                  : Style.False,
                interacted
                  ? Style.Object(t.atoms.bg_contrast_25)
                  : interaction.pressed
                  ? Style.Object(t.atoms.bg)
                  : Style.False,
              ])}
            >
              {switch imageUri {
              | Some(uri) if Bindings.JsValue.isTruthy(uri) =>
                <Bindings.ExpoImage.LazyThumbnail
                  style={Style.Array([RescriptUi.aspectCard])}
                  source={{uri: uri}}
                  accessibilityIgnoresInvertColors=true
                  loading=#lazy
                  useAppleWebpCodec=true
                />
              | _ => Bindings.ReactElements.undefined
              }}
              <Bindings.NativeView
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.ptSm,
                  hasMedia ? RescriptUi.borderT : Style.False,
                  Style.Object(
                    interacted
                      ? t.atoms->RescriptUi.borderContrastHigh
                      : t.atoms.border_contrast_low,
                  ),
                  Style.Object(dict{"gap": Bindings.JsValue.toUnknown(3)}),
                  flagStyle(isStandard, RescriptUi.ptMd),
                ])}
              >
                <Bindings.NativeView
                  style={Style.Array([
                    RescriptUi.pbXs,
                    RescriptUi.pxMd,
                    Style.Object(dict{"gap": Bindings.JsValue.toUnknown(3)}),
                    flagStyle(
                      isStandard,
                      Style.Array([
                        Style.Object(dict{"gap": Bindings.JsValue.toUnknown(5)}),
                        RescriptUi.pbSm,
                      ]),
                    ),
                  ])}
                >
                  <RescriptUi.Text
                    emoji=true
                    numberOfLines=3.0
                    style={Style.Array([
                      RescriptUi.textMd,
                      RescriptUi.fontSemiBold,
                      RescriptUi.leadingSnug,
                      flagStyle(isStandard, Style.Array([RescriptUi.textLg, RescriptUi.fontBold])),
                    ])}
                  >
                    {React.string(view.title)}
                  </RescriptUi.Text>
                  {Bindings.JsValue.isTruthy(view.description)
                    ? <RescriptUi.Text
                        emoji=true
                        numberOfLines={Bindings.JsValue.isTruthy(view.thumb) ? 2.0 : 4.0}
                        style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}
                      >
                        {React.string(view.description)}
                      </RescriptUi.Text>
                    : Bindings.ReactElements.undefined}
                  {switch isStandard {
                  | None => Bindings.ReactElements.undefined
                  | Some(false) => Bindings.ReactElements.falseNode
                  | Some(true)
                    if Bindings.JsValue.isTruthy(view.createdAt) ||
                    Bindings.JsValue.isTruthy(view.readingTime) =>
                    <Bindings.NativeView
                      style={Style.Array([
                        RescriptUi.flexRow,
                        RescriptUi.alignCenter,
                        RescriptUi.gapMd,
                        Style.Object(dict{"paddingTop": Bindings.JsValue.toUnknown(2)}),
                      ])}
                    >
                      {switch view.createdAt {
                      | Some(date) if Bindings.JsValue.isTruthy(date) =>
                        <RescriptUi.Text
                          style={Style.Array([
                            RescriptUi.textXs,
                            RescriptUi.leadingSnug,
                            Style.Object(t.atoms.text_contrast_medium),
                          ])}
                        >
                          {React.string(niceDate(i18n, date, #long, #none))}
                        </RescriptUi.Text>
                      | Some(date) => React.string(date)
                      | None => Bindings.ReactElements.undefined
                      }}
                      {switch view.readingTime {
                      | Some(time) if Bindings.JsValue.isTruthy(time) =>
                        <Bindings.NativeView
                          style={Style.Array([
                            RescriptUi.flexRow,
                            RescriptUi.alignCenter,
                            RescriptUi.gap2xs,
                          ])}
                        >
                          {React.jsx(
                            SvgIconClock.\"Clock_Stroke2_Corner0_Rounded",
                            dict{
                              "size": Bindings.JsValue.toUnknown("xs"),
                              "style": Bindings.JsValue.toUnknown(t.atoms.text_contrast_medium),
                            },
                          )}
                          <RescriptUi.Text
                            style={Style.Array([
                              RescriptUi.textXs,
                              RescriptUi.leadingSnug,
                              Style.Object(t.atoms.text_contrast_medium),
                            ])}
                          >
                            {React.string(
                              l(
                                Lingui.msg({
                                  message: Lingui.pluralText(
                                    readingTimeValue(view),
                                    {one: "#m", other: "#m"},
                                  ),
                                  comment: "How long it takes to read an article, in minutes. Displayed in a short form, e.g. \"5m\" for 5 minutes.",
                                }),
                              ),
                            )}
                          </RescriptUi.Text>
                        </Bindings.NativeView>
                      | Some(time) => React.float(time)
                      | None => Bindings.ReactElements.undefined
                      }}
                    </Bindings.NativeView>
                  | Some(true) =>
                    view.readingTime->Option.mapOr(Bindings.ReactElements.undefined, React.float)
                  }}
                </Bindings.NativeView>
              </Bindings.NativeView>
              {!sourcePresent
                ? <Bindings.NativeView style={Style.Array([RescriptUi.pxMd])}>
                    <Divider />
                    <Bindings.NativeView style={Style.Array([RescriptUi.pySm])}>
                      <StandardSiteMetaRow preview=?preview view />
                    </Bindings.NativeView>
                  </Bindings.NativeView>
                : Bindings.ReactElements.falseNode}
            </Bindings.NativeView>
          ),
        },
      )}
      {sourcePresent
        ? <Bindings.NativeView>
            <Divider />
            <StandardSitePublicationCard.Footer
              preview=?preview
              view
              onPress=onPressPublication
              onLongPress=?onLongPressPublication
              themeColors
              interactedOuter=interacted
              onEmbedInteractionCallback=?onEmbedInteractionCallback
            />
          </Bindings.NativeView>
        : Bindings.ReactElements.FalsyChild.make(Bindings.JsValue.toUnknown(view.source))}
    </Bindings.NativeView>
  }
})

let make = \"StandardSiteEmbed"
let \"SubscribeButton" = StandardSiteSubscribeButton.\"SubscribeButton"
let \"PublicationCard" = StandardSitePublicationCard.\"PublicationCard"
let \"PublicationFooter" = StandardSitePublicationCard.\"PublicationFooter"
