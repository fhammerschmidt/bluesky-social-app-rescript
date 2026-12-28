module Style = NativeStyle

module Inner = {
  type props = {key?: string, feed: LiveEventTypes.feed}

  let make = React.component(({feed}: props) => {
    let (l, update, variables) = LiveEventBannerUi.useDismiss(feed, #sidebar)
    switch variables {
    | Nullable.Value(_) => React.null
    | _ =>
      <NativeView style={Style.Array([RescriptUi.relative])}>
        <LiveEventFeedCardCompact feed metricContext=#sidebar />
        <NativeView
          style={Style.Array([
            RescriptUi.justifyCenter,
            RescriptUi.absolute,
            Style.Object(
              dict{
                "top": JsValue.toUnknown(0.),
                "right": JsValue.toUnknown(6.),
                "bottom": JsValue.toUnknown(0.),
              },
            ),
          ])}
        >
          {LiveEventBannerUi.dismissButton(feed, l, update, Style.Array([RescriptUi.z10]))}
        </NativeView>
      </NativeView>
    }
  })
}

let \"SidebarLiveEventFeedsBanner" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let events = LiveEventContext.useUserPreferencedLiveEvents()
  events.feeds->Array.map(feed => <Inner feed key=feed.id />)->React.array
})

let make = \"SidebarLiveEventFeedsBanner"
