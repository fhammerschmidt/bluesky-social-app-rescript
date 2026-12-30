module Style = NativeStyle

module Button = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    style: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

let logoSize = 52.0
let rankSize = 24.0
let rankOffset = -6.0

@inline(never)
let rankText = (translate, rank) =>
  translate(
    Lingui.msg({
      message: Lingui.macroTemplate`#${Lingui.Number(rank)}`,
      comment: "Rank of an app in a ranked list, e.g. “#1”.",
    }),
  )

@react.component
let make = (~app: UseAtmosphereAppsQuery.app, ~metric, ~rank=?) => {
  let {translate} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let analytics = PostUi.useAnalytics()
  let metricContext = AtmosphereMetricsContext.useAtmosphereMetricContext()
  let control = BadgeUi.useDialogControl()
  let categories = AtmosphereAppCategories.useAtmosphereAppCategories()
  let category = AppCardParts.categoryLabel(categories, app.category)
  let knownFollowers =
    app.profile
    ->Nullable.toOption
    ->Option.flatMap(p => ProfileModeration.viewer(p)->Nullable.toOption)
    ->Option.flatMap(v => ProfileModeration.knownFollowers(v)->Nullable.toOption)
  if app.title === "" {
    React.null
  } else {
    <>
      <Button
        testID="appListCard"
        label={translate(Lingui.msgTag`View details for ${Lingui.Text(app.title)}`)}
        accessibilityHint=""
        onPress={() => {
          AppCardMetricEvents.log(
            analytics,
            metricContext,
            metric,
            MetricEvent.atmosphereAppCardDetailsOpened,
          )
          BadgeUi.openDialog(control)
        }}
        style={Style.Array([RescriptUi.wFull])}
      >
        {({hovered, pressed}) => {
          let bg = hovered || pressed ? theme.atoms.bg_contrast_25 : theme.atoms.bg
          <NativeView
            style={Style.Array([
              RescriptUi.flex1,
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.gapMd,
              RescriptUi.pxLg,
              RescriptUi.pySm,
              Style.Object(bg),
            ])}
          >
            <NativeView>
              <NativeView
                style={Style.Array([
                  RescriptUi.roundedMd,
                  RescriptUi.overflowHidden,
                  Style.Object(RescriptUi.bgContrast50(theme.atoms)),
                  Style.Object(
                    dict{
                      "width": JsValue.toUnknown(logoSize),
                      "height": JsValue.toUnknown(logoSize),
                    },
                  ),
                ])}
              >
                {switch app.logo {
                | Some(logo) if logo !== "" =>
                  <>
                    <ExpoImage.StringSource
                      source=logo
                      contentFit=#cover
                      accessible=false
                      style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
                    />
                    <MediaInsetBorder style={Style.Array([RescriptUi.roundedMd])} />
                  </>
                | _ => ReactElements.undefined
                }}
              </NativeView>
              {switch rank {
              | Some(rank) =>
                <NativeView
                  style={Style.Array([
                    RescriptUi.absolute,
                    RescriptUi.alignCenter,
                    RescriptUi.justifyCenter,
                    RescriptUi.roundedFull,
                    Style.Object(
                      dict{
                        "top": JsValue.toUnknown(rankOffset),
                        "left": JsValue.toUnknown(rankOffset),
                        "minWidth": JsValue.toUnknown(rankSize),
                        "height": JsValue.toUnknown(rankSize),
                        "paddingHorizontal": JsValue.toUnknown(4.0),
                        "borderWidth": JsValue.toUnknown(1.5),
                      },
                    ),
                    Style.Object(theme.atoms.bg_contrast_25),
                    Style.Object(theme.atoms.border_contrast_low),
                    RescriptUi.themeShadowSm(theme.atoms),
                  ])}
                >
                  <RescriptUi.Text
                    style={Style.Array([
                      RescriptUi.textXs,
                      RescriptUi.fontBold,
                      Style.Object(theme.atoms.text),
                      Style.Object(dict{"lineHeight": JsValue.toUnknown(rankSize - 3.0)}),
                    ])}
                  >
                    {React.string(rankText(translate, Int.toFloat(rank)))}
                  </RescriptUi.Text>
                </NativeView>
              | None => ReactElements.undefined
              }}
            </NativeView>
            <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
              <RescriptUi.Text
                numberOfLines=1.0 style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}
              >
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.textMd,
                    RescriptUi.fontBold,
                    Style.Object(theme.atoms.text),
                  ])}
                >
                  {React.string(app.title)}
                </RescriptUi.Text>
                {switch category {
                | Some(category) if category !== "" =>
                  <RescriptUi.Text
                    style={Style.Array([
                      RescriptUi.textSm,
                      Style.Object(theme.atoms.text_contrast_medium),
                    ])}
                  >
                    {React.string(" · " ++ category)}
                  </RescriptUi.Text>
                | _ => ReactElements.undefined
                }}
              </RescriptUi.Text>
              {switch app.description {
              | Some(description) if description !== "" =>
                <RescriptUi.Text
                  numberOfLines=1.0
                  style={Style.Array([
                    RescriptUi.textSm,
                    RescriptUi.leadingSnug,
                    Style.Object(theme.atoms.text_contrast_medium),
                  ])}
                >
                  {React.string(description)}
                </RescriptUi.Text>
              | _ => ReactElements.undefined
              }}
            </NativeView>
            {switch knownFollowers {
            | Some(followers)
              if JsValue.isTruthy(
                KnownFollowers.shouldShowKnownFollowers(Nullable.make(followers)),
              ) =>
              <FacePile
                profiles={ProfileModeration.followers(followers)}
                count={ProfileModeration.knownFollowersCount(followers)}
                borderColor={RescriptUi.backgroundColor(bg)}
              />
            | _ => ReactElements.undefined
            }}
          </NativeView>
        }}
      </Button>
      <AppDialog control app metric />
    </>
  }
}

let \"AppListCard" = make
