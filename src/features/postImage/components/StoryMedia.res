module Style = NativeStyle

let validAspect = ratio => JsValue.isFiniteNumber(ratio) && ratio > 0.0 ? Math.max(ratio, 0.5) : 1.0

module Photo = {
  type props = {photo: StoryMediaModel.photo, style?: Style.t}
  @get external rawStyle: props => Style.t = "style"

  let make = React.component(@directive("'use memo'") (props: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.flex1,
        Style.Object(theme.atoms.bg_contrast_25),
        rawStyle(props),
      ])}
    >
      <ExpoImage.Uri
        source={{uri: props.photo.fullsize}}
        contentFit=#cover
        accessibilityIgnoresInvertColors=true
        style={Style.Array([RescriptUi.flex1])}
      />
    </NativeView>
  })
}

module Photos = {
  type props = {photos: array<StoryMediaModel.photo>}

  let make = React.component(@directive("'use memo'") (props: props) => {
    let photos = props.photos
    let at = index => JsArray.getAtNumber(photos, index)
    switch JsArray.rawLength(photos) {
    | 1.0 =>
      let dims = at(0.0).aspectRatio
      let ratio =
        JsValue.isTruthy(dims) && Nullable.getUnsafe(dims).height > 0.0
          ? Nullable.getUnsafe(dims).width / Nullable.getUnsafe(dims).height
          : Float.Constants.nan
      <NativeView style={Style.Array([RescriptUi.mtSm])}>
        <AutoSizedImage.Constrained aspectRatio={validAspect(ratio)}>
          <Photo photo={at(0.0)} />
        </AutoSizedImage.Constrained>
      </NativeView>
    | count =>
      let square = Style.Object(
        dict{"flex": JsValue.toUnknown(1.0), "aspectRatio": JsValue.toUnknown(1.0)},
      )
      <NativeView
        style={Style.Array([
          RescriptUi.mtSm,
          RescriptUi.gapXs,
          RescriptUi.roundedMd,
          RescriptUi.overflowHidden,
        ])}
      >
        {switch count {
        | 2.0 =>
          <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapXs])}>
            <Photo photo={at(0.0)} style=square />
            <Photo photo={at(1.0)} style=square />
          </NativeView>
        | 3.0 =>
          <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapXs])}>
            <Photo photo={at(0.0)} style=square />
            <NativeView style={Style.Array([square, RescriptUi.gapXs])}>
              <Photo photo={at(1.0)} style=RescriptUi.flex1 />
              <Photo photo={at(2.0)} style=RescriptUi.flex1 />
            </NativeView>
          </NativeView>
        | _ =>
          <>
            <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapXs])}>
              <Photo
                photo={at(0.0)}
                style={Style.Object(
                  dict{"flex": JsValue.toUnknown(1.0), "aspectRatio": JsValue.toUnknown(1.5)},
                )}
              />
              <Photo
                photo={at(1.0)}
                style={Style.Object(
                  dict{"flex": JsValue.toUnknown(1.0), "aspectRatio": JsValue.toUnknown(1.5)},
                )}
              />
            </NativeView>
            <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapXs])}>
              <Photo
                photo={at(2.0)}
                style={Style.Object(
                  dict{"flex": JsValue.toUnknown(1.0), "aspectRatio": JsValue.toUnknown(1.5)},
                )}
              />
              <Photo
                photo={at(3.0)}
                style={Style.Object(
                  dict{"flex": JsValue.toUnknown(1.0), "aspectRatio": JsValue.toUnknown(1.5)},
                )}
              />
            </NativeView>
          </>
        }}
      </NativeView>
    }
  })
}

module PlayButton = {
  type props = {size?: float}

  let make = React.component(@directive("'use memo'") (props: props) => {
    let size = props.size->Option.getOr(32.0)
    let theme = RescriptUi.useTheme()
    let isLight = RescriptUi.themeName(theme) === "light"
    let bg = isLight ? RescriptUi.contrast25(theme.palette) : RescriptUi.contrast975(theme.palette)
    let fg = isLight ? RescriptUi.contrast975(theme.palette) : RescriptUi.contrast25(theme.palette)
    // The usual elevation shadow does not survive Android image capture.
    <NativeView
      style={Style.Array([
        RescriptUi.roundedFull,
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(size + size / 1.5),
            "height": JsValue.toUnknown(size + size / 1.5),
            "backgroundColor": JsValue.toUnknown(RescriptUi.alpha(bg, 0.7)),
          },
        ),
      ])}
    >
      {React.jsx(
        SvgIconPlay.\"Play_Filled_Corner0_Rounded",
        dict{"width": JsValue.toUnknown(size), "fill": JsValue.toUnknown(fg)},
      )}
    </NativeView>
  })
}

module Still = {
  type props = {
    uri: Nullable.t<string>,
    aspectRatio: float,
    minMobileAspectRatio?: float,
    isGif?: bool,
  }

  @obj
  external constrainedProps: (
    ~aspectRatio: float,
    ~minMobileAspectRatio: option<float>,
    ~children: React.element,
  ) => AutoSizedImage.constrainedProps = ""

  let make = React.component(@directive("'use memo'") (props: props) => {
    let isGif = props.isGif->Option.getOr(false)
    let theme = RescriptUi.useTheme()
    React.jsxs(
      AutoSizedImage.\"ConstrainedImage",
      constrainedProps(
        ~aspectRatio=props.aspectRatio,
        ~minMobileAspectRatio=props.minMobileAspectRatio,
        ~children=React.array([
          JsValue.isTruthy(props.uri)
            ? <ExpoImage.Uri
                source={{uri: Nullable.getUnsafe(props.uri)}}
                contentFit=#cover
                accessibilityIgnoresInvertColors=true
                style={Style.Array([RescriptUi.flex1])}
              />
            : React.null,
          isGif
            ? <Fill
                style={Style.Array([
                  RescriptUi.themeName(theme) === "light"
                    ? Style.Object(RescriptUi.bgContrast975(theme.atoms))
                    : Style.Object(theme.atoms.bg),
                  Style.Object(dict{"opacity": JsValue.toUnknown(0.2)}),
                ])}
              />
            : ReactElements.falseNode,
          <NativeView
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.inset0,
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
            ])}
          >
            <PlayButton />
          </NativeView>,
          isGif
            ? <NativeView
                style={Style.Array([
                  RescriptUi.absolute,
                  RescriptUi.roundedSm,
                  RescriptUi.pXs,
                  Style.Object(theme.atoms.bg_contrast_25),
                  Style.Object(
                    dict{
                      "bottom": JsValue.toUnknown(RescriptUi.padding(RescriptUi.pXs)),
                      "right": JsValue.toUnknown(RescriptUi.padding(RescriptUi.pXs)),
                      "opacity": JsValue.toUnknown(0.8),
                    },
                  ),
                ])}
              >
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.fontBold,
                    Style.Object(dict{"fontSize": JsValue.toUnknown(8.0)}),
                  ])}
                >
                  {React.jsx(Lingui.transComponent, Lingui.msgTag`GIF`)}
                </RescriptUi.Text>
              </NativeView>
            : ReactElements.falseNode,
        ]),
      ),
    )
  })
}

module Video = {
  type props = {video: LexiconBindings.viewEmbed}

  let make = React.component(@directive("'use memo'") (props: props) => {
    let dims = StoryMediaModel.videoAspect(props.video)
    let ratio = JsValue.isTruthy(dims)
      ? Nullable.getUnsafe(dims).width / Nullable.getUnsafe(dims).height
      : Float.Constants.nan
    <Still
      uri={StoryMediaModel.videoThumb(props.video)}
      aspectRatio={validAspect(ratio)}
      minMobileAspectRatio={14.0 / 9.0}
      isGif={StoryMediaModel.videoPresentation(props.video) === Nullable.make("gif")}
    />
  })
}

module LinkCard = {
  type props = {link: PostEmbedUi.link, colors: StoryMediaModel.colors}

  let make = React.component(@directive("'use memo'") (props: props) => {
    let link = props.link
    let colors = props.colors
    let player = EmbedPlayer.parseEmbedPlayerFromUrl(link.uri)
    let playerKind = player->Option.map(player => EmbedPlayer.getEmbedPlayerMediaType(player.type_))
    switch player {
    | Some(player)
      if playerKind === Some(#gif) && JsValue.isTruthy(StoryMediaModel.linkThumb(link)) =>
      let ratio = switch player.dimensions {
      | Some(dims) => dims.width / dims.height
      | None => Float.Constants.nan
      }
      <Still uri={StoryMediaModel.linkThumb(link)} aspectRatio={validAspect(ratio)} isGif=true />
    | _ =>
      let isVideo = playerKind === Some(#video)
      let imageAspect = switch player {
      | Some(player) if isVideo =>
        EmbedPlayer.getPlayerAspect({
          type_: player.type_,
          hasThumb: true,
          width: StoryGeometry.cardWidth,
        }).aspectRatio->Option.getOr(16.0 / 9.0)
      | _ => RescriptUi.aspectRatio(RescriptUi.aspectCard)
      }
      <NativeView
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.roundedMd,
          RescriptUi.overflowHidden,
          RescriptUi.border,
          Style.Object(dict{"borderColor": JsValue.toUnknown(colors.hairline)}),
        ])}
      >
        {JsValue.isTruthy(StoryMediaModel.linkThumb(link))
          ? <NativeView
              style={Style.Array([
                RescriptUi.borderB,
                Style.Object(
                  dict{
                    "aspectRatio": JsValue.toUnknown(imageAspect),
                    "borderColor": JsValue.toUnknown(colors.hairline),
                  },
                ),
              ])}
            >
              <ExpoImage.Uri
                source={{uri: Nullable.getUnsafe(StoryMediaModel.linkThumb(link))}}
                contentFit=#cover
                accessibilityIgnoresInvertColors=true
                style={Style.Array([RescriptUi.flex1])}
              />
              {isVideo
                ? <NativeView
                    style={Style.Array([
                      RescriptUi.absolute,
                      RescriptUi.inset0,
                      RescriptUi.alignCenter,
                      RescriptUi.justifyCenter,
                    ])}
                  >
                    <PlayButton />
                  </NativeView>
                : ReactElements.falseNode}
            </NativeView>
          : React.null}
        <NativeView
          style={Style.Array([
            RescriptUi.pxSm,
            RescriptUi.ptSm,
            RescriptUi.pbXs,
            Style.Object(dict{"gap": JsValue.toUnknown(3.0)}),
          ])}
        >
          <RescriptUi.Text
            emoji=true
            numberOfLines=2.0
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.fontSemiBold,
              RescriptUi.leadingSnug,
              Style.Object(dict{"color": JsValue.toUnknown(colors.text)}),
            ])}
          >
            {
              let title = link.title
              React.string(JsValue.isTruthy(title) ? title : link.uri)
            }
          </RescriptUi.Text>
          {JsValue.isTruthy(link.description)
            ? <RescriptUi.Text
                emoji=true
                numberOfLines=2.0
                style={Style.Array([
                  RescriptUi.textXs,
                  RescriptUi.leadingSnug,
                  Style.Object(dict{"color": JsValue.toUnknown(colors.text)}),
                ])}
              >
                {React.string(link.description)}
              </RescriptUi.Text>
            : React.null}
        </NativeView>
        <NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gap2xs,
            RescriptUi.mxSm,
            RescriptUi.pbSm,
            Style.Object(
              dict{
                "paddingTop": JsValue.toUnknown(6.0),
                "borderTopWidth": JsValue.toUnknown(1.0),
                "borderTopColor": JsValue.toUnknown(colors.hairline),
              },
            ),
          ])}
        >
          {React.jsx(
            SvgIconGlobe.\"Earth_Stroke2_Corner0_Rounded",
            dict{"size": JsValue.toUnknown("xs"), "fill": JsValue.toUnknown(colors.muted)},
          )}
          <RescriptUi.Text
            numberOfLines=1.0
            style={Style.Array([
              RescriptUi.text2Xs,
              Style.Object(dict{"color": JsValue.toUnknown(colors.muted)}),
            ])}
          >
            {React.string(UrlHelpers.toNiceDomain(link.uri))}
          </RescriptUi.Text>
        </NativeView>
      </NativeView>
    }
  })
}

type props = {
  embed: unknown,
  moderation: Nullable.t<ProfileModeration.decision>,
  colors: StoryMediaModel.colors,
}

@obj
external embedProps: (
  ~embed: unknown,
  ~moderation: Nullable.t<ProfileModeration.decision>,
  ~viewContext: PostEmbed.viewContext,
  ~allowNestedQuotes: bool,
) => PostEmbed.embedProps = ""

// Draw stills rather than the live feed players. Embedded records still use
// the ordinary feed renderer with nested quotes disabled.
@get external embedValue: props => unknown = "embed"
@get external moderationValue: props => Nullable.t<ProfileModeration.decision> = "moderation"
@get external colorsValue: props => StoryMediaModel.colors = "colors"

let \"StoryMedia" = React.component(@directive("'use memo'") (props: props) => {
  let embed = embedValue(props)
  let moderation = moderationValue(props)
  let colors = colorsValue(props)
  switch StoryMediaModel.getStoryPhotos(embed) {
  | Nullable.Value(photos) => <Photos photos />
  | _ =>
    switch LexiconBindings.asType(LexiconBindings.videoView, embed) {
    | Nullable.Value(video) => <Video video />
    | _ =>
      switch LexiconBindings.asType(LexiconBindings.shareExternalView, embed) {
      | Nullable.Value(view) => <LinkCard link={StoryMediaModel.externalLink(view)} colors />
      | _ =>
        React.jsx(
          PostEmbed.\"Embed",
          embedProps(~embed, ~moderation, ~viewContext=#Feed, ~allowNestedQuotes=false),
        )
      }
    }
  }
})

let make = \"StoryMedia"
