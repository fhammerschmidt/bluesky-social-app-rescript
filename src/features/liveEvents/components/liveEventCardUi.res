module Style = NativeStyle
module V = JsValue

type cardProps = {feed: LiveEventTypes.feed, metricContext: LiveEventTypes.metricContext}

type breakpoints = {gtPhone: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"

module Link = {
  type interaction = {hovered: bool, pressed: bool}

  type props = {
    to: string,
    label: string,
    style: Style.t,
    onPress: unit => unit,
    children: interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

let metric = (
  ax,
  event: MetricEvent.event<LiveMetricPayloads.liveEventsFeedBannerSeen>,
  feed: LiveEventTypes.feed,
  context: LiveEventTypes.metricContext,
) => PostUi.metricEvent(ax, event, {feed: feed.url, context})

let useFeedUrl = (feed: LiveEventTypes.feed) => React.useMemo1(() =>
    // Validated in multiple places on the backend.
    UrlHelpers.isBskyCustomFeedUrl(feed.url) ? Url.pathname(Url.make(feed.url)) : "/"
  , [feed.url])

let useImpression = (ax, feed, metricContext) =>
  Once.useCallOnce(
    Some(() => metric(ax, MetricEvent.liveEventsFeedBannerSeen, feed, metricContext)),
  )(None)

let image = (layout: LiveEventTypes.layout) =>
  <ExpoImage.Blurhash
    accessibilityIgnoresInvertColors=true
    source={{uri: layout.image}}
    placeholder={{blurhash: layout.blurhash}}
    style={Style.Array([
      RescriptUi.absolute,
      RescriptUi.inset0,
      RescriptUi.wFull,
      RescriptUi.hFull,
    ])}
    contentFit=#cover
    placeholderContentFit=#cover
    useAppleWebpCodec=true
  />

let hoverGradient = (color, hovered, pressed) =>
  <ExpoLinearGradient.Background
    colors={[color, RescriptUi.alpha(color, 0.)]}
    locations={[0., 1.]}
    start={{x: 0., y: 0.}}
    end={{x: 1., y: 0.}}
    style={Style.Array([
      RescriptUi.absolute,
      RescriptUi.inset0,
      RescriptUi.transitionOpacity,
      Style.Object(
        dict{
          "transitionDuration": V.toUnknown("200ms"),
          "opacity": V.toUnknown(hovered || pressed ? 0.6 : 0.),
        },
      ),
    ])}
  />

let textGradient = (colors, locations) =>
  <ExpoLinearGradient.Background
    colors
    locations
    start={{x: 0., y: 0.}}
    end={{x: 1., y: 0.}}
    style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
  />
