module Style = NativeStyle

@inline let minHeight = 320.0
@inline let width = 340.0
let logoSize = 60.0
let logoShadow = "0 2px 8px rgba(0, 0, 0, 0.3)"

let getOverlayColor = (app: UseAtmosphereAppsQuery.app) =>
  app.overlayColor->Option.filter(color => RegExp.test(/^#[0-9a-f]{6}$/i, color))

module ThemeProvider = {
  type props = {theme: [#light | #dark], children: React.element}
  @module("#/alf") external make: React.component<props> = "ThemeProvider"
}

@module("#/alf") external useNamedTheme: [#light | #dark] => RescriptUi.theme = "useTheme"

module Button = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    ref?: ReactRef.callback<unknown>,
    tabIndex?: int,
    onFocus?: unit => unit,
    onHoverIn: unit => unit,
    onHoverOut: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@react.component
let make = (
  ~app: UseAtmosphereAppsQuery.app,
  ~metric,
  ~focusProps: option<GenericGallery.itemFocusProps>=?,
) => {
  let {translate} = Lingui.useLingui()
  let overlayColor = getOverlayColor(app)
  let lightTheme = useNamedTheme(#light)
  let darkTheme = useNamedTheme(#dark)
  let themeName = switch overlayColor {
  | Some(color)
    if ColorGeneration.contrastRatioOption(
      color,
      RescriptUi.color(lightTheme.atoms.text),
    )->Option.getOr(0.0) >
      ColorGeneration.contrastRatioOption(
        color,
        RescriptUi.color(darkTheme.atoms.text),
      )->Option.getOr(0.0) =>
    #light
  | _ => #dark
  }
  let theme = themeName === #light ? lightTheme : darkTheme
  let appTheme = RescriptUi.useTheme()
  let analytics = PostUi.useAnalytics()
  let metricContext = AtmosphereMetricsContext.useAtmosphereMetricContext()
  let categories = AtmosphereAppCategories.useAtmosphereAppCategories()
  let category = AppCardParts.categoryLabel(categories, app.category)
  let control = BadgeUi.useDialogControl()
  let reducedMotion = Reanimated.useReducedMotion()
  let {
    state: hovered,
    onIn: onHoverIn,
    onOut: onHoverOut,
  } = UseInteractionState.useInteractionState()
  let base = overlayColor->Option.getOr(RescriptUi.backgroundColor(theme.atoms.bg))
  let cursorStyle = GenericGallery.useItemCursorStyle()
  if app.title === "" {
    React.null
  } else {
    let subtleColor = RescriptUi.alpha(RescriptUi.color(theme.atoms.text), 0.7)
    let bannerBox = Style.Object(
      dict{
        "top": JsValue.toUnknown(0.0),
        "left": JsValue.toUnknown(0.0),
        "right": JsValue.toUnknown(0.0),
        "aspectRatio": JsValue.toUnknown(2.0),
      },
    )
    let cardBorder = switch overlayColor {
    | Some(color) => Style.Object(dict{"borderColor": JsValue.toUnknown(color)})
    | None =>
      Style.Object(
        hovered ? appTheme.atoms.border_contrast_medium : appTheme.atoms.border_contrast_low,
      )
    }
    <ThemeProvider theme=themeName>
      <Button
        testID="appCard"
        label={translate(Lingui.msgTag`View details for ${Lingui.Text(app.title)}`)}
        accessibilityHint=""
        onPress={() => {
          AppCardMetricEvents.log(
            analytics,
            metricContext,
            metric,
            #"atmosphere:appCard:detailsOpened",
          )
          BadgeUi.openDialog(control)
        }}
        ref=?{focusProps->Option.map(p => p.focusRef)}
        tabIndex=?{focusProps->Option.flatMap(p => p.tabIndex)}
        onFocus=?{focusProps->Option.map(p => p.onFocus)}
        onHoverIn
        onHoverOut
        style={Style.Array([
          RescriptUi.flexGrow,
          RescriptUi.wFull,
          RescriptUi.alignStretch,
          RescriptUi.overflowHidden,
          RescriptUi.roundedLg,
          RescriptUi.border,
          cardBorder,
          Style.Object(
            dict{
              "minHeight": JsValue.toUnknown(minHeight),
              "backgroundColor": JsValue.toUnknown(base),
            },
          ),
          cursorStyle,
        ])}
      >
        <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.justifyEnd])}>
          {switch app.banner {
          | Some(banner) if banner !== "" =>
            <NativeView
              accessible=false
              importantForAccessibility=#"no-hide-descendants"
              style={Style.Array([
                RescriptUi.absolute,
                RescriptUi.inset0,
                Style.Object(dict{"backgroundColor": JsValue.toUnknown(base)}),
              ])}
            >
              <NativeView
                style={Style.Array([
                  RescriptUi.absolute,
                  bannerBox,
                  Style.Object(
                    dict{
                      "opacity": JsValue.toUnknown(0.6),
                      "mixBlendMode": JsValue.toUnknown("luminosity"),
                    },
                  ),
                ])}
              >
                <ExpoImage.StringSource
                  source=banner
                  contentFit=#cover
                  accessibilityIgnoresInvertColors=true
                  style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
                />
              </NativeView>
              <ExpoLinearGradient.Background
                colors={[RescriptUi.alpha(base, 0.0), base]}
                locations={[0.5, 1.0]}
                style={Style.Array([RescriptUi.absolute, bannerBox])}
              />
            </NativeView>
          | _ => ReactElements.undefined
          }}
          <NativeView>
            <NativeView
              pointerEvents=#none
              style={Style.Array([
                RescriptUi.absolute,
                RescriptUi.inset0,
                Style.Object(
                  dict{
                    "top": JsValue.toUnknown(-32.0),
                    "transformOrigin": JsValue.toUnknown("bottom"),
                    "transform": JsValue.toUnknown([dict{"scaleY": hovered ? 1.5 : 1.0}]),
                  },
                ),
                reducedMotion
                  ? Style.False
                  : RescriptUi.web(
                      Style.Object(
                        dict{
                          "transitionProperty": JsValue.toUnknown("transform"),
                          "transitionDuration": JsValue.toUnknown("400ms"),
                          "transitionTimingFunction": JsValue.toUnknown(
                            "cubic-bezier(0.22, 1, 0.36, 1)",
                          ),
                        },
                      ),
                    ),
              ])}
            >
              <ExpoLinearGradient.Background
                colors={[
                  RescriptUi.alpha(base, 0.0),
                  RescriptUi.alpha(base, 0.15),
                  RescriptUi.alpha(base, 0.55),
                  RescriptUi.alpha(base, 0.9),
                  base,
                ]}
                locations={[0.0, 0.3, 0.5, 0.7, 1.0]}
                style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
              />
            </NativeView>
            <NativeView style={Style.Array([RescriptUi.gapMd, RescriptUi.pLg])}>
              <NativeView
                style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapMd])}
              >
                {switch app.logo {
                | Some(logo) if logo !== "" =>
                  <NativeView
                    style={Style.Array([
                      RescriptUi.relative,
                      RescriptUi.roundedMd,
                      Style.Object(
                        dict{
                          "width": JsValue.toUnknown(logoSize),
                          "height": JsValue.toUnknown(logoSize),
                          "boxShadow": JsValue.toUnknown(logoShadow),
                        },
                      ),
                    ])}
                  >
                    <ExpoImage.StringSource
                      source=logo
                      contentFit=#cover
                      accessible=false
                      style={Style.Array([
                        RescriptUi.roundedMd,
                        Style.Object(
                          dict{
                            "width": JsValue.toUnknown(logoSize),
                            "height": JsValue.toUnknown(logoSize),
                          },
                        ),
                      ])}
                    />
                    <MediaInsetBorder style={Style.Array([RescriptUi.roundedMd])} />
                  </NativeView>
                | _ => ReactElements.undefined
                }}
                <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
                  <RescriptUi.Text
                    numberOfLines=1.0
                    style={Style.Array([
                      RescriptUi.text2xl,
                      RescriptUi.fontBold,
                      RescriptUi.leadingTight,
                      Style.Object(theme.atoms.text),
                    ])}
                  >
                    {React.string(app.title)}
                  </RescriptUi.Text>
                  {switch category {
                  | Some(label) if label !== "" =>
                    <RescriptUi.Text
                      numberOfLines=1.0
                      style={Style.Array([
                        RescriptUi.textSm,
                        RescriptUi.leadingSnug,
                        Style.Object(dict{"color": JsValue.toUnknown(subtleColor)}),
                      ])}
                    >
                      {React.string(label)}
                    </RescriptUi.Text>
                  | _ => ReactElements.undefined
                  }}
                </NativeView>
              </NativeView>
              {switch app.description {
              | Some(description) if description !== "" =>
                <RescriptUi.Text
                  numberOfLines=3.0
                  style={Style.Array([
                    RescriptUi.textSm,
                    RescriptUi.leadingSnug,
                    Style.Object(theme.atoms.text),
                    Style.Object(dict{"minHeight": JsValue.toUnknown(60.0)}),
                  ])}
                >
                  {React.string(description)}
                </RescriptUi.Text>
              | _ => ReactElements.undefined
              }}
              <AppCardParts.Followers
                profile=app.profile size=#md color=subtleColor borderColor=base
              />
            </NativeView>
          </NativeView>
        </NativeView>
      </Button>
      <AppThemeProvider>
        <AppDialog control app metric />
      </AppThemeProvider>
    </ThemeProvider>
  }
}

let \"AppFeaturedCard" = make
let \"APP_FEATURED_CARD_MIN_HEIGHT" = minHeight
let \"APP_FEATURED_CARD_WIDTH" = width
