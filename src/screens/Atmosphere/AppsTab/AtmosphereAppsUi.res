type app = UseAtmosphereAppsQuery.app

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
