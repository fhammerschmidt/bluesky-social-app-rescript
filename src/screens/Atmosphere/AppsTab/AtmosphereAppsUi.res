type app = UseAtmosphereAppsQuery.app

module AppListCard = {
  type props = {app: app, rank?: int, metric: AtmosphereAppMetric.metric}

  @module("#/components/atmosphere/apps/AppListCard")
  external make: React.component<props> = "AppListCard"
}

module FeaturedApps = {
  type props = {apps: array<app>}

  @module("#/screens/Atmosphere/ActivityTab/components/FeaturedAppsInterstitial")
  external make: React.component<props> = "FeaturedApps"
}

module FeaturedAppsSkeleton = {
  type props = {}

  @module("#/screens/Atmosphere/ActivityTab/components/FeaturedAppsInterstitial")
  external make: React.component<props> = "FeaturedAppsSkeleton"
}

module Content = {
  type props = {
    ref: React.ref<Nullable.t<Reanimated.scrollView>>,
    testID: string,
    alwaysBounceVertical: bool,
    refreshControl: React.element,
    contentContainerStyle: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Layout")
  external make: React.component<props> = "Content"
}

type metricContext = {tab?: [#combined | #apps], surface: [#tab | #activityList | #appDialog]}

@module("#/components/atmosphere/metrics/context")
external useAtmosphereMetricContext: unit => option<metricContext> = "useAtmosphereMetricContext"

type loadMetrics = {logRefresh: unit => unit}

@module("#/screens/Atmosphere/metrics/useLoadMetrics")
external useLoadMetrics: {hasData: bool, isError: bool, itemCount: int} => loadMetrics =
  "useLoadMetrics"
