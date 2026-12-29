module Style = NativeStyle

@module("#/components/atmosphere/apps/AppFeaturedCard")
external cardWidth: float = "APP_FEATURED_CARD_WIDTH"

@module("#/components/atmosphere/apps/AppFeaturedCard")
external cardMinHeight: float = "APP_FEATURED_CARD_MIN_HEIGHT"

type featuredMetric = {
  ...AtmosphereAppMetric.metric,
  interstitial: option<AtmosphereMetricTypes.interstitial>,
}

type featuredFields = {
  interstitial: option<AtmosphereMetricTypes.interstitial>,
  hasSocialProof: bool,
}

@val @scope("Object")
external addFeaturedFields: (
  @as(json`{}`) _,
  AtmosphereAppMetric.metric,
  featuredFields,
) => featuredMetric = "assign"

let getFeaturedAppMetric = (
  app: UseAtmosphereAppsQuery.app,
  metric,
  interstitial,
): featuredMetric => {
  let hasSocialProof = switch app.profile {
  | Nullable.Value(profile) =>
    Option.isSome(ProfileModeration.followersCount(profile)->Nullable.toOption) ||
    ProfileModeration.viewer(profile)
    ->Nullable.toOption
    ->Option.flatMap(viewer => ProfileModeration.knownFollowers(viewer)->Nullable.toOption)
    ->Option.mapOr(false, known => Array.length(ProfileModeration.followers(known)) > 0)
  | _ => false
  }
  addFeaturedFields(metric, {interstitial, hasSocialProof})
}

module AppFeaturedCard = {
  type props = {
    app: UseAtmosphereAppsQuery.app,
    metric: featuredMetric,
    focusProps: GenericGallery.itemFocusProps,
  }

  @module("#/components/atmosphere/apps/AppFeaturedCard")
  external make: React.component<props> = "AppFeaturedCard"
}

let viewMoreCardWidth = 240.0
let previewLogoSize = 48.0
let previewLogoCount = 6

module AppCardSkeleton = {
  @react.component
  let make = () =>
    <Skeleton.Box
      style={Style.Array([
        RescriptUi.flexShrink0,
        RescriptUi.roundedLg,
        Style.Object(
          dict{"width": JsValue.toUnknown(cardWidth), "height": JsValue.toUnknown(cardMinHeight)},
        ),
      ])}
    />
}

module LoadingCarousel = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    <NativeView
      testID="activityFeedFeaturedAppsSkeleton"
      accessibilityRole=#progressbar
      accessibilityLabel={translate(Lingui.msgTag`Loading featured apps`)}
      accessibilityHint=""
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.gapSm,
        RescriptUi.pxLg,
        RescriptUi.overflowHidden,
      ])}
    >
      <AppCardSkeleton />
      <AppCardSkeleton />
    </NativeView>
  }
}

type logo = {id: string, uri: string}

module LogoGrid = {
  @react.component
  let make = (~logos=?) => {
    let tiles =
      logos->Option.mapOr(
        Array.fromInitializer(~length=previewLogoCount, _ => None),
        Array.map(_, logo => Some(logo)),
      )
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.flexWrap,
        RescriptUi.justifyCenter,
        RescriptUi.gapSm,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(previewLogoSize * 3.0 + 8.0 * 2.0)}),
      ])}
    >
      {tiles
      ->Array.mapWithIndex((tile, index) =>
        switch tile {
        | Some(logo) =>
          <NativeView
            key=logo.id
            style={Style.Array([
              RescriptUi.relative,
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(previewLogoSize),
                  "height": JsValue.toUnknown(previewLogoSize),
                },
              ),
            ])}
          >
            <ExpoImage.StringSource
              source=logo.uri
              contentFit=#cover
              accessible=false
              style={Style.Array([
                RescriptUi.roundedMd,
                Style.Object(
                  dict{
                    "width": JsValue.toUnknown(previewLogoSize),
                    "height": JsValue.toUnknown(previewLogoSize),
                  },
                ),
              ])}
            />
            <MediaInsetBorder style=RescriptUi.roundedMd />
          </NativeView>
        | None =>
          <Skeleton.Box
            key={Int.toString(index)}
            style={Style.Array([
              RescriptUi.roundedMd,
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(previewLogoSize),
                  "height": JsValue.toUnknown(previewLogoSize),
                },
              ),
            ])}
          />
        }
      )
      ->React.array}
    </NativeView>
  }
}

module ViewMoreApps = {
  @react.component
  let make = (~featuredIds, ~onPress, ~focusProps) => {
    let {translate} = Lingui.useLingui()
    let query = UseAtmosphereAppsQuery.useAtmosphereAppsQuery()
    let catalog = ReactQuery.fullData(query)->Option.getOr([])
    let isPending = ReactQuery.fullPendingObserved(query)
    let withLogos = catalog->Array.filterMap(app =>
      switch app.UseAtmosphereAppsQuery.logo {
      | Some(uri) if uri !== "" => Some({id: app.id, uri})
      | _ => None
      }
    )
    let logos =
      Array.concat(
        withLogos->Array.filter(logo => !Array.includes(featuredIds, logo.id)),
        withLogos->Array.filter(logo => Array.includes(featuredIds, logo.id)),
      )->Array.slice(~start=0, ~end=previewLogoCount)
    <Interstitial.ViewMoreCard
      testID="activityFeedFeaturedAppsViewMore"
      label={translate(Lingui.msgTag`View more apps`)}
      title={translate(Lingui.msgTag`View more apps`)}
      preview=?{if isPending {
        Some(<LogoGrid />)
      } else if logos->Array.length > 0 {
        Some(<LogoGrid logos />)
      } else {
        None
      }}
      onPress
      focusProps
    />
  }
}

module Cards = {
  @react.component
  let make = (~apps: array<UseAtmosphereAppsQuery.app>, ~interstitial=?, ~onPressSeeMore=?) => {
    let {translate} = Lingui.useLingui()
    if Array.length(apps) === 0 {
      React.null
    } else {
      <NativeView style=RescriptUi.pxLg>
        <GenericGallery.RootView
          snapToItems=true
          stretch=true
          label={translate(Lingui.msgTag`Featured apps`)}
          testID="atmosphereAppsGallery"
        >
          {apps
          ->Array.mapWithIndex((app, index) => {
            let metric = getFeaturedAppMetric(
              app,
              AtmosphereAppMetric.getAppMetric({app, position: index}),
              interstitial,
            )
            <GenericGallery.ItemView key=app.id label=app.title>
              {ReactElements.RenderChild.renderer(focusProps =>
                <NativeView style={Style.Array([RescriptUi.flexGrow])}>
                  <NativeView
                    style={Style.Array([
                      RescriptUi.flexGrow,
                      Style.Object(dict{"width": JsValue.toUnknown(cardWidth)}),
                    ])}
                  >
                    <AppFeaturedCard app metric focusProps />
                  </NativeView>
                </NativeView>
              )}
            </GenericGallery.ItemView>
          })
          ->React.array}
          {switch onPressSeeMore {
          | Some(onPressSeeMore) =>
            <GenericGallery.ItemView key="viewMore">
              {ReactElements.RenderChild.renderer(focusProps =>
                <NativeView
                  style={Style.Array([
                    RescriptUi.flexGrow,
                    Style.Object(dict{"width": JsValue.toUnknown(viewMoreCardWidth)}),
                  ])}
                >
                  <ViewMoreApps
                    featuredIds={apps->Array.map(app => app.id)} onPress=onPressSeeMore focusProps
                  />
                </NativeView>
              )}
            </GenericGallery.ItemView>
          | None => ReactElements.undefined
          }}
        </GenericGallery.RootView>
      </NativeView>
    }
  }
}

type phase = Loading | Hidden | Ready(array<UseAtmosphereAppsQuery.app>)

@react.component
let make = (~onPressSeeMore=?) => {
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let metricContext = AtmosphereMetricsContext.useAtmosphereMetricContext()
  let query = UseAtmosphereAppsQuery.useAtmosphereFeaturedAppsQuery()
  let apps = ReactQuery.fullData(query)->Option.getOr([])->FeaturedApps.getFeaturedAppsHalf(#first)
  let onPressSeeMoreWithMetric = onPressSeeMore->Option.map(onPress =>
    () => {
      metricContext->Option.forEach(context =>
        AtmosphereMetricTypes.featuredSeeMoreMetric(analytics, context)
      )
      onPress()
    }
  )
  let phase = if ReactQuery.fullPendingObserved(query) {
    Loading
  } else if Array.length(apps) === 0 {
    Hidden
  } else {
    Ready(apps)
  }
  switch phase {
  | Hidden => React.null
  | Loading | Ready(_) =>
    <Interstitial.Frame
      testID="activityFeedFeaturedApps"
      icon=SvgIconWindow.\"Window_Stroke2_Corner2_Rounded"
      title={translate(Lingui.msgTag`Featured apps`)}
      subtitle={translate(
        Lingui.msg({
          message: "Blogging, photos, livestreams and more",
          comment: "Under the “Featured apps” heading in the Activity feed.",
        }),
      )}
    >
      {switch phase {
      | Loading => <LoadingCarousel />
      | Ready(apps) =>
        <Cards apps interstitial=#featuredApps onPressSeeMore=?onPressSeeMoreWithMetric />
      | Hidden => React.null
      }}
    </Interstitial.Frame>
  }
}

let \"FeaturedAppsInterstitial" = make
