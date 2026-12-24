module Style = Bindings.NativeStyle

let \"ExploreScreenLiveEventFeedsBanner" = React.component((
  _props: SettingsScreenUi.emptyProps,
) => {
  let t = RescriptUi.useTheme()
  let events = LiveEventContext.useLiveEvents()
  events.feeds
  ->Array.map(feed =>
    <Bindings.NativeView
      key=feed.id
      style={Style.Array([
        RescriptUi.pLg,
        RescriptUi.borderB,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <LiveEventFeedCardWide feed metricContext=#explore />
    </Bindings.NativeView>
  )
  ->React.array
})
