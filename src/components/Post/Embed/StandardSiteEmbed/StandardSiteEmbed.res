module Style = NativeStyle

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
    | Nullable.Value(uri) if JsValue.isTruthy(uri) => uri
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
  let hasMedia = JsValue.isTruthy(imageUri)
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
  let metric = (kind: MetricEvent.event<EmbedMetricPayloads.embedStandardSiteView>, url) =>
    PostUi.metricEvent(ax, kind, {url: url})
  let onPress = () => {
    haptics.tap()
    onEmbedInteractionCallback->Option.forEach(f => f())
    metric(MetricEvent.embedStandardSiteArticlePress, view.uri)
  }
  let onLongPress = AppEnv.isNative
    ? Some(
        () => {
          if JsValue.isTruthy(view.uri) {
            haptics.longPress()
            Sharing.shareUrl(view.uri)->ignore
            metric(MetricEvent.embedStandardSiteArticleLongPress, view.uri)
          }
        },
      )
    : None
  let onPressPublication = () => {
    haptics.tap()
    onEmbedInteractionCallback->Option.forEach(f => f())
    metric(MetricEvent.embedStandardSitePublicationPress, publicationUrl(view))
  }
  let onLongPressPublication = AppEnv.isNative
    ? Some(
        () => {
          let uri = publicationUrl(view)
          if JsValue.isTruthy(uri) {
            haptics.longPress()
            Sharing.shareUrl(uri)->ignore
            metric(MetricEvent.embedStandardSitePublicationLongPress, uri)
          }
        },
      )
    : None
  if JsValue.isTruthy(isStandardPublication) {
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
    let sourcePresent = JsValue.isTruthy(view.source)
    <NativeView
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
          "peek": JsValue.toUnknown(true),
          "shouldProxy": JsValue.toUnknown(true),
          "to": JsValue.toUnknown(view.uri),
          "label": JsValue.toUnknown(
            JsValue.isTruthy(view.title)
              ? view.title
              : l(Lingui.msgTag`Open link to ${Lingui.Text(niceUrl)}`),
          ),
          "onPress": JsValue.toUnknown(onPress),
          "onLongPress": JsValue.toUnknown(onLongPress),
          "style": JsValue.toUnknown(Style.Array([RescriptUi.roundedLg])),
          ...RescriptUi.webProps(
            dict{
              "onMouseEnter": JsValue.toUnknown(onInteract),
              "onMouseLeave": JsValue.toUnknown(onInteractOut),
            },
          ),
          "onFocus": JsValue.toUnknown(onInteract),
          "onBlur": JsValue.toUnknown(onInteractOut),
          "children": JsValue.toUnknown((interaction: RescriptUi.interaction) =>
            <NativeView
              style={Style.Array([
                RescriptUi.wFull,
                RescriptUi.overflowHidden,
                // The outer container cannot clip the peek lift. Round each half.
                Style.Object(
                  dict{
                    "borderTopLeftRadius": JsValue.toUnknown(roundedLgRadius),
                    "borderTopRightRadius": JsValue.toUnknown(roundedLgRadius),
                  },
                ),
                !sourcePresent
                  ? Style.Object(
                      dict{
                        "borderBottomLeftRadius": JsValue.toUnknown(roundedLgRadius),
                        "borderBottomRightRadius": JsValue.toUnknown(roundedLgRadius),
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
              | Some(uri) if JsValue.isTruthy(uri) =>
                <ExpoImage.LazyThumbnail
                  style={Style.Array([RescriptUi.aspectCard])}
                  source={{uri: uri}}
                  accessibilityIgnoresInvertColors=true
                  loading=#lazy
                  useAppleWebpCodec=true
                />
              | _ => ReactElements.undefined
              }}
              <NativeView
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.ptSm,
                  hasMedia ? RescriptUi.borderT : Style.False,
                  Style.Object(
                    interacted
                      ? t.atoms->RescriptUi.borderContrastHigh
                      : t.atoms.border_contrast_low,
                  ),
                  Style.Object(dict{"gap": JsValue.toUnknown(3)}),
                  flagStyle(isStandard, RescriptUi.ptMd),
                ])}
              >
                <NativeView
                  style={Style.Array([
                    RescriptUi.pbXs,
                    RescriptUi.pxMd,
                    Style.Object(dict{"gap": JsValue.toUnknown(3)}),
                    flagStyle(
                      isStandard,
                      Style.Array([
                        Style.Object(dict{"gap": JsValue.toUnknown(5)}),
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
                  {JsValue.isTruthy(view.description)
                    ? <RescriptUi.Text
                        emoji=true
                        numberOfLines={JsValue.isTruthy(view.thumb) ? 2.0 : 4.0}
                        style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}
                      >
                        {React.string(view.description)}
                      </RescriptUi.Text>
                    : ReactElements.undefined}
                  {switch isStandard {
                  | None => ReactElements.undefined
                  | Some(false) => ReactElements.falseNode
                  | Some(true)
                    if JsValue.isTruthy(view.createdAt) || JsValue.isTruthy(view.readingTime) =>
                    <NativeView
                      style={Style.Array([
                        RescriptUi.flexRow,
                        RescriptUi.alignCenter,
                        RescriptUi.gapMd,
                        Style.Object(dict{"paddingTop": JsValue.toUnknown(2)}),
                      ])}
                    >
                      {switch view.createdAt {
                      | Some(date) if JsValue.isTruthy(date) =>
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
                      | None => ReactElements.undefined
                      }}
                      {switch view.readingTime {
                      | Some(time) if JsValue.isTruthy(time) =>
                        <NativeView
                          style={Style.Array([
                            RescriptUi.flexRow,
                            RescriptUi.alignCenter,
                            RescriptUi.gap2xs,
                          ])}
                        >
                          {React.jsx(
                            SvgIconClock.\"Clock_Stroke2_Corner0_Rounded",
                            dict{
                              "size": JsValue.toUnknown("xs"),
                              "style": JsValue.toUnknown(t.atoms.text_contrast_medium),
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
                        </NativeView>
                      | Some(time) => React.float(time)
                      | None => ReactElements.undefined
                      }}
                    </NativeView>
                  | Some(true) =>
                    view.readingTime->Option.mapOr(ReactElements.undefined, React.float)
                  }}
                </NativeView>
              </NativeView>
              {!sourcePresent
                ? <NativeView style={Style.Array([RescriptUi.pxMd])}>
                    <Divider />
                    <NativeView style={Style.Array([RescriptUi.pySm])}>
                      <StandardSiteMetaRow preview=?preview view />
                    </NativeView>
                  </NativeView>
                : ReactElements.falseNode}
            </NativeView>
          ),
        },
      )}
      {sourcePresent
        ? <NativeView>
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
          </NativeView>
        : ReactElements.FalsyChild.make(JsValue.toUnknown(view.source))}
    </NativeView>
  }
})

let make = \"StandardSiteEmbed"
let \"SubscribeButton" = StandardSiteSubscribeButton.\"SubscribeButton"
let \"PublicationCard" = StandardSitePublicationCard.\"PublicationCard"
let \"PublicationFooter" = StandardSitePublicationCard.\"PublicationFooter"
