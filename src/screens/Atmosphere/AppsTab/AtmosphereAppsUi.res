type app = UseAtmosphereAppsQuery.app

module AppListCard = {
  type props = {app: app, rank?: int, metric: AtmosphereAppMetric.metric}

  @module("#/components/atmosphere/apps/AppListCard")
  external make: React.component<props> = "AppListCard"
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
