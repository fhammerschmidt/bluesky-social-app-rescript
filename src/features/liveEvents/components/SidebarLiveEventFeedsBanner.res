module Style = Bindings.NativeStyle

module Inner = {
  type props = {key?: string, feed: LiveEventCardUi.feed}

  let make = React.component(({feed}: props) => {
    let (l, update, variables) = LiveEventBannerUi.useDismiss(feed, #sidebar)
    switch variables {
    | Nullable.Value(_) => React.null
    | _ =>
      <Bindings.NativeView style={Style.Array([RescriptUi.relative])}>
        <LiveEventFeedCardCompact feed metricContext=#sidebar />
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.justifyCenter,
            RescriptUi.absolute,
            Style.Object(
              dict{
                "top": Bindings.JsValue.toUnknown(0.),
                "right": Bindings.JsValue.toUnknown(6.),
                "bottom": Bindings.JsValue.toUnknown(0.),
              },
            ),
          ])}
        >
          {LiveEventBannerUi.dismissButton(feed, l, update, Style.Array([RescriptUi.z10]))}
        </Bindings.NativeView>
      </Bindings.NativeView>
    }
  })
}

let \"SidebarLiveEventFeedsBanner" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let events = LiveEventBannerUi.useUserPreferencedLiveEvents()
  events.feeds->Array.map(feed => <Inner feed key=feed.id />)->React.array
})
