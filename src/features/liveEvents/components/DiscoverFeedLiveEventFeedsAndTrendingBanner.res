module Style = NativeStyle

module Inner = {
  type props = {key?: string, feed: LiveEventTypes.feed}

  let make = React.component(({feed}: props) => {
    let (l, update, variables) = LiveEventBannerUi.useDismiss(feed, #discover)
    switch variables {
    | Nullable.Value(_) => React.null
    | _ =>
      <>
        <NativeView style={Style.Array([RescriptUi.pxLg, RescriptUi.ptMd, RescriptUi.pbXs])}>
          <NativeView>
            <LiveEventFeedCardWide feed metricContext=#discover />
            {LiveEventBannerUi.dismissButton(
              feed,
              l,
              update,
              Style.Array([
                RescriptUi.absolute,
                RescriptUi.z10,
                Style.Object(
                  dict{
                    "top": JsValue.toUnknown(6.),
                    "right": JsValue.toUnknown(6.),
                  },
                ),
              ]),
            )}
          </NativeView>
        </NativeView>
      </>
    }
  })
}

let \"DiscoverFeedLiveEventFeedsAndTrendingBanner" = React.component((
  _props: SettingsScreenUi.emptyProps,
) => {
  let events = LiveEventContext.useUserPreferencedLiveEvents()
  let {rightNavVisible} = LiveEventBannerUi.useLayoutBreakpoints()

  // On desktop, we show in the sidebar.
  if events.feeds->Array.length == 0 || rightNavVisible {
    React.null
  } else {
    events.feeds->Array.map(feed => <Inner feed key=feed.id />)->React.array
  }
})
