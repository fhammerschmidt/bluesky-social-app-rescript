module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@module("#/env") external isNative: bool = "IS_NATIVE"

type props = {
  link: PostEmbedUi.link,
  onOpen?: unit => unit,
  post?: RescriptAtproto.PostView.t,
  style?: Style.t,
  hideAlt?: bool,
}

@get external styleValue: props => Style.t = "style"

module MediaLink = {
  type props = {
    label: string,
    to: string,
    shouldProxy: bool,
    peek: bool,
    style: Style.t,
    onPress: unit => unit,
    onLongPress: option<unit => unit>,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

let \"ExternalEmbed" = React.component((props: props) => {
  let {link, ?onOpen, ?post, ?hideAlt} = props
  let style = styleValue(props)
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  let haptics = ProfileLinkDialogUi.useHaptics()
  let externalEmbedPrefs = ExternalMediaPrefs.useExternalEmbedsPrefs()
  let niceUrl = UrlHelpers.toNiceDomain(link.uri)
  let imageUri = link.thumb
  let embedPlayerParams = React.useMemo2(() => {
    let? Some(params) = EmbedPlayer.parseEmbedPlayerFromUrl(link.uri)
    let canShow =
      externalEmbedPrefs
      ->Nullable.toOption
      ->Option.flatMap(prefs => ExternalMediaPrefs.get(prefs, params.source)) != Some(#hide)
    canShow || EmbedPlayer.exemptExternalEmbedSources->Set.has(params.source) ? Some(params) : None
  }, (link.uri, externalEmbedPrefs))
  let hasMedia = Bindings.JsValue.isTruthy(imageUri) || Option.isSome(embedPlayerParams)
  let onPress = () => {
    haptics.tap()
    onOpen->Option.forEach(callback => callback())
  }
  let onShareExternal = isNative
    ? Some(
        () => {
          if Bindings.JsValue.isTruthy(link.uri) {
            haptics.longPress()
            InviteLinkUi.shareUrl(link.uri)->ignore
          }
        },
      )
    : None
  switch embedPlayerParams {
  | Some(params) if params.source == #tenor || params.source == #klipy =>
    let parsedAlt = GifDescription.parseAltFromGIFDescription(link.description)
    <Bindings.NativeView.Styled style>
      <Gif
        params
        thumb=link.thumb
        altText=parsedAlt.alt
        isPreferredAltText=parsedAlt.isPreferred
        hideAlt=?hideAlt
      />
    </Bindings.NativeView.Styled>
  | _ =>
    <MediaLink
      label={Bindings.JsValue.isTruthy(link.title)
        ? link.title
        : l(Lingui.msgTag`Open link to ${Lingui.Text(niceUrl)}`)}
      to=link.uri
      shouldProxy=true
      peek=true
      style={Style.Array([RescriptUi.roundedMd])}
      onPress
      onLongPress=onShareExternal
    >
      {({hovered, pressed}) =>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.transitionColor,
            RescriptUi.flexCol,
            RescriptUi.roundedMd,
            RescriptUi.overflowHidden,
            RescriptUi.wFull,
            RescriptUi.border,
            pressed ? Style.Object(t.atoms.bg) : Style.False,
            style,
            Style.Object(
              hovered ? t.atoms->RescriptUi.borderContrastHigh : t.atoms.border_contrast_low,
            ),
          ])}
        >
          {switch imageUri {
          | Some(uri) if Bindings.JsValue.isTruthy(uri) && Option.isNone(embedPlayerParams) =>
            <Bindings.ExpoImage.LazyThumbnail
              style={Style.Array([RescriptUi.aspectCard])}
              source={{uri: uri}}
              accessibilityIgnoresInvertColors=true
              loading=#lazy
              useAppleWebpCodec=true
            />
          | _ => Bindings.ReactElements.undefined
          }}
          {switch embedPlayerParams {
          | Some(params) if Bindings.JsValue.isTruthy(params.isGif) => <ExternalGif link params />
          | Some(params) => <ExternalPlayer link params post=?post />
          | None => Bindings.ReactElements.undefined
          }}
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flex1,
              RescriptUi.ptSm,
              Style.Object(dict{"gap": Bindings.JsValue.toUnknown(3)}),
              hasMedia ? RescriptUi.borderT : Style.False,
              Style.Object(
                hovered ? t.atoms->RescriptUi.borderContrastHigh : t.atoms.border_contrast_low,
              ),
            ])}
          >
            <Bindings.NativeView
              style={Style.Array([
                Style.Object(dict{"gap": Bindings.JsValue.toUnknown(3)}),
                RescriptUi.pbXs,
                RescriptUi.pxMd,
              ])}
            >
              {
                let hideTitle =
                  embedPlayerParams->Option.mapOr(false, params =>
                    Bindings.JsValue.isTruthy(params.isGif) ||
                    Bindings.JsValue.isTruthy(params.dimensions)
                  )
                !hideTitle
                  ? <RescriptUi.Text
                      emoji=true
                      numberOfLines=3.0
                      style={Style.Array([
                        RescriptUi.textMd,
                        RescriptUi.fontSemiBold,
                        RescriptUi.leadingSnug,
                      ])}
                    >
                      {React.string(Bindings.JsValue.isTruthy(link.title) ? link.title : link.uri)}
                    </RescriptUi.Text>
                  : Bindings.ReactElements.falseNode
              }
              {Bindings.JsValue.isTruthy(link.description)
                ? <RescriptUi.Text
                    emoji=true
                    numberOfLines={Bindings.JsValue.isTruthy(link.thumb) ? 2.0 : 4.0}
                    style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}
                  >
                    {React.string(link.description)}
                  </RescriptUi.Text>
                : Bindings.ReactElements.undefined}
            </Bindings.NativeView>
            <Bindings.NativeView style={Style.Array([RescriptUi.pxMd])}>
              <Divider />
              <Bindings.NativeView
                style={Style.Array([
                  RescriptUi.flexRow,
                  RescriptUi.alignCenter,
                  RescriptUi.gap2xs,
                  RescriptUi.pbSm,
                  Style.Object(dict{"paddingTop": Bindings.JsValue.toUnknown(6)}),
                ])}
              >
                {React.jsx(
                  SvgIconEarth.\"Earth_Stroke2_Corner0_Rounded",
                  dict{
                    "size": Bindings.JsValue.toUnknown("xs"),
                    "style": Bindings.JsValue.toUnknown(
                      Style.Array([
                        RescriptUi.transitionColor,
                        Style.Object(
                          hovered
                            ? t.atoms.text_contrast_medium
                            : t.atoms->RescriptUi.textContrastLow,
                        ),
                      ]),
                    ),
                  },
                )}
                <RescriptUi.Text
                  numberOfLines=1.0
                  style={Style.Array([
                    RescriptUi.transitionColor,
                    RescriptUi.textXs,
                    RescriptUi.leadingSnug,
                    Style.Object(
                      hovered ? t.atoms.text_contrast_high : t.atoms.text_contrast_medium,
                    ),
                  ])}
                >
                  {React.string(UrlHelpers.toNiceDomain(link.uri))}
                </RescriptUi.Text>
              </Bindings.NativeView>
            </Bindings.NativeView>
          </Bindings.NativeView>
        </Bindings.NativeView>}
    </MediaLink>
  }
})

let make = \"ExternalEmbed"
