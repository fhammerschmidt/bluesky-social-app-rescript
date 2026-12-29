module Style = NativeStyle

let \"ExploreScreenLiveEventFeedsBanner" = React.component((
  _props: SettingsScreenUi.emptyProps,
) => {
  let t = RescriptUi.useTheme()
  let events = LiveEventContext.useLiveEvents()
  events.feeds
  ->Array.map(feed =>
    <NativeView
      key=feed.id
      style={Style.Array([
        RescriptUi.pLg,
        RescriptUi.borderB,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <LiveEventFeedCardWide feed metricContext=#explore />
    </NativeView>
  )
  ->React.array
})

let make = \"ExploreScreenLiveEventFeedsBanner"
