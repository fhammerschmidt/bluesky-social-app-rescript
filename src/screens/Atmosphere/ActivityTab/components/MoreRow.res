module Types = ActivityRowTypes
module Style = NativeStyle

let maxNames = 2
let imageSize = 36.0
let imageOverlap = 12.0
let imageRing = 2.0

module Link = {
  type props = {
    testID: string,
    to: string,
    label: string,
    onHoverIn: unit => unit,
    onHoverOut: unit => unit,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

@get external articleTitle: AtmosphereContent.articleView => string = "title"
@get external galleryTitle: AtmosphereContent.galleryView => string = "title"
@get external livestreamTitle: AtmosphereContent.livestreamView => string = "title"

let contentTitle = content =>
  switch content {
  | AtmosphereContent.Article({view}) => articleTitle(view)
  | Publication({view}) => view.title
  | Gallery({view}) => galleryTitle(view)
  | Livestream({view}) => livestreamTitle(view)
  }

@inline(never)
let title = (translate, content, count) =>
  switch content {
  | AtmosphereContent.Article(_) =>
    translate(
      Lingui.msg({
        message: Lingui.pluralText(count, {one: "# more article", other: "# more articles"}),
        comment: "Below a few of someone’s articles, opens the rest of them.",
      }),
    )
  | Publication(_) =>
    translate(
      Lingui.msg({
        message: Lingui.pluralText(
          count,
          {one: "# more publication", other: "# more publications"},
        ),
        comment: "Below one of the publications someone subscribed to, opens the rest of them.",
      }),
    )
  | Gallery(_) =>
    translate(
      Lingui.msg({
        message: Lingui.pluralText(count, {one: "# more gallery", other: "# more galleries"}),
        comment: "Below a few of someone’s photo galleries, opens the rest of them.",
      }),
    )
  | Livestream(_) => ""
  }

@inline(never)
let moreNames = (translate, list, unnamed) =>
  translate(
    Lingui.msg({
      message: Lingui.pluralText(unnamed, {one: `${list} and # more`, other: `${list} and # more`}),
      comment: "Names a few articles, publications or galleries in a list, then counts the others, e.g. “Lab Notes, The Tropopause and 4 more”.",
    }),
  )

module ImageStack = {
  @react.component
  let make = (~images) => {
    let theme = RescriptUi.useTheme()
    let cardBackgroundColor = CardBackgroundTint.useCardBackgroundColor()
    <NativeView
      testID="activityGroupListImages"
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        Style.Object(dict{"marginLeft": JsValue.toUnknown(-imageRing)}),
      ])}
    >
      {images
      ->Array.mapWithIndex((image, index) =>
        <NativeView
          key={GroupLayout.imageKey(image)}
          style={Style.Array([
            Style.Object(
              dict{
                "marginLeft": JsValue.toUnknown(index === 0 ? 0.0 : -imageOverlap),
                "borderWidth": JsValue.toUnknown(imageRing),
                "borderRadius": JsValue.toUnknown(RescriptUi.roundedSmRadius + imageRing),
                "borderColor": JsValue.toUnknown(cardBackgroundColor),
                "zIndex": JsValue.toUnknown(Array.length(images) - index),
              },
            ),
          ])}
        >
          {switch image {
          | GroupLayout.PublicationImage({view}) =>
            <PublicationIcon
              view
              size=imageSize
              author={Nullable.fromOption(ActivityContentFields.publicationAuthor(view))}
            />
          | Image({uri}) =>
            <NativeView
              style={Style.Array([
                RescriptUi.roundedSm,
                RescriptUi.overflowHidden,
                Style.Object(theme.atoms.bg_contrast_25),
                Style.Object(
                  dict{
                    "width": JsValue.toUnknown(imageSize),
                    "height": JsValue.toUnknown(imageSize),
                  },
                ),
              ])}
            >
              <ExpoImage.Thumbnail
                source={{uri: Nullable.make(uri)}}
                contentFit=#cover
                accessibilityIgnoresInvertColors=true
                style={Style.Array([RescriptUi.wFull, RescriptUi.hFull])}
              />
              <MediaInsetBorder opaque=true style={Style.Array([RescriptUi.roundedSm])} />
            </NativeView>
          }}
        </NativeView>
      )
      ->React.array}
    </NativeView>
  }
}

@react.component
let make = (~row, ~position, ~uris, ~items: array<Types.groupItem>) => {
  let {translate} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let analytics = PostUi.useAnalytics()
  let haptics = HomeHeaderUi.useHaptics()
  let metricContext = AtmosphereMetricsContext.useAtmosphereMetricContext()
  let {
    state: hovered,
    onIn: onHoverIn,
    onOut: onHoverOut,
  } = UseInteractionState.useInteractionState()
  switch row {
  | Types.Warning(_) => React.null
  | Card({collection, content}) =>
    let count = Array.length(uris)
    let images = GroupLayout.getMoreRowImages(items)
    let names =
      items
      ->Array.filterMap(item => {
        if ProfileModeration.blur(item.moderation) {
          None
        } else {
          let title = contentTitle(item.content)->String.trim
          title === "" ? None : Some(title)
        }
      })
      ->Array.slice(~start=0, ~end=maxNames)
    let title = title(translate, content, Int.toFloat(count))
    let list = Array.join(names, ", ")
    let unnamed = count - Array.length(names)
    let subtitle =
      Array.length(names) > 0 && unnamed > 0
        ? moreNames(translate, list, Int.toFloat(unnamed))
        : list
    <NativeView
      testID="activityGroupMore"
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.overflowHidden,
        RescriptUi.roundedLg,
        RescriptUi.border,
        Style.Object(theme.atoms.bg),
        Style.Object(
          hovered ? theme.atoms.border_contrast_medium : theme.atoms.border_contrast_low,
        ),
      ])}
    >
      <CardBackgroundTint />
      <Link
        testID="activityGroupListMore"
        to={ActivityListLinks.makeActivityListLink(uris)}
        label={Array.join([title, subtitle]->Array.filter(name => name !== ""), ", ")}
        onHoverIn
        onHoverOut
        onPress={() => {
          HomeHeaderUi.tap(haptics)->ignore
          metricContext->Option.forEach(context =>
            AtmosphereMetricTypes.viewAllMetric(
              analytics,
              {
                tab: ?context.tab,
                surface: context.surface,
                subjectCount: count,
                position,
                activityCollection: (collection :> string),
                source: #moreRow,
              },
            )
          )
        }}
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.justifyStart,
          RescriptUi.gapMd,
          RescriptUi.pyMd,
          RescriptUi.pxLg,
        ])}
      >
        {Array.length(images) > 0 ? <ImageStack images /> : ReactElements.falseNode}
        <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
          <RescriptUi.Text
            testID="activityGroupListTitle"
            numberOfLines=1.0
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.fontBold,
              RescriptUi.leadingSnug,
              Style.Object(theme.atoms.text),
            ])}
          >
            {React.string(title)}
          </RescriptUi.Text>
          {subtitle !== ""
            ? <RescriptUi.Text
                testID="activityGroupListNames"
                numberOfLines=1.0
                style={Style.Array([
                  RescriptUi.textSm,
                  RescriptUi.leadingSnug,
                  Style.Object(theme.atoms.text_contrast_medium),
                ])}
              >
                {React.string(subtitle)}
              </RescriptUi.Text>
            : ReactElements.falseNode}
        </NativeView>
        {React.jsx(
          SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("sm"),
            "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text_contrast_medium)),
          },
        )}
      </Link>
    </NativeView>
  }
}
