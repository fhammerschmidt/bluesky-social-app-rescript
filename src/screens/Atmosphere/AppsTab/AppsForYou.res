module Ui = RescriptUi
module Style = NativeStyle

let sectionSize = 5

let getPopularApps = apps =>
  apps
  ->Array.filter(app => SortApps.getKnownFollowerCount(app) > 0.0)
  ->SortApps.sortByKnownFollowers
  ->Array.slice(~start=0, ~end=sectionSize)

let createdAt = (app: UseAtmosphereAppsQuery.app) =>
  app.profile
  ->Nullable.toOption
  ->Option.flatMap(profile => ProfileModeration.createdAt(profile)->Nullable.toOption)
  ->Option.getOr("")
  ->JsDate.parse

let getLatestApps = apps => {
  let dated = apps->Array.filter(app => !Float.isNaN(createdAt(app)))
  JsArray.sort(dated, (x, y) => createdAt(y) - createdAt(x))->ignore
  dated->Array.slice(~start=0, ~end=sectionSize)
}

type featured = Loading | Hidden | Ready(array<UseAtmosphereAppsQuery.app>)

module FeaturedSection = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let query = UseAtmosphereAppsQuery.useAtmosphereFeaturedAppsQuery()
    let apps =
      query->ReactQuery.fullData->Option.getOr([])->FeaturedApps.getFeaturedAppsHalf(#second)
    let phase = if query->ReactQuery.fullPendingObserved {
      Loading
    } else if apps->Array.length === 0 {
      Hidden
    } else {
      Ready(apps)
    }
    switch phase {
    | Hidden => React.null
    | Loading | Ready(_) =>
      <Bleed>
        <NativeView testID="atmosphereAppsFeatured" style={Style.Array([Ui.gapMd, Ui.pbMd])}>
          <AppListHeader
            title={translate(
              Lingui.msg({
                message: "Featured",
                comment: "Heading for a carousel of apps picked by Bluesky.",
              }),
            )}
          />
          {switch phase {
          | Loading => <FeaturedAppsInterstitial.LoadingCarousel />
          | Ready(apps) => <FeaturedAppsInterstitial.Cards apps />
          | Hidden => React.null
          }}
        </NativeView>
      </Bleed>
    }
  }
}

module AppListSection = {
  @react.component
  let make = (~testID, ~title, ~apps: array<UseAtmosphereAppsQuery.app>, ~ranked=false) =>
    <NativeView testID style={Ui.gapXs}>
      <AppListHeader title />
      <NativeView>
        {React.array(
          Array.mapWithIndex(apps, (app, position) =>
            <AtmosphereAppsUi.AppListCard
              key=app.id
              app
              rank=?{ranked ? Some(position + 1) : None}
              metric={AtmosphereAppMetric.getAppMetric({app, position, selectedCategory: "all"})}
            />
          ),
        )}
      </NativeView>
    </NativeView>
}

@react.component
let make = (~apps) => {
  let {translate} = Lingui.useLingui()
  let popular = getPopularApps(apps)
  let latest = getLatestApps(apps)
  <NativeView style={Style.Array([Ui.gapLg, Ui.ptSm])}>
    <FeaturedSection />
    {if popular->Array.length > 0 {
      <AppListSection
        testID="atmosphereAppsPopular"
        title={translate(Lingui.msgTag`Popular with people you follow`)}
        apps=popular
        ranked=true
      />
    } else {
      React.null
    }}
    {if latest->Array.length > 0 {
      <AppListSection
        testID="atmosphereAppsLatest"
        title={translate(
          Lingui.msg({
            message: "Latest",
            comment: "Heading for the apps that most recently joined Bluesky.",
          }),
        )}
        apps=latest
      />
    } else {
      React.null
    }}
  </NativeView>
}
