module Style = Bindings.NativeStyle
module V = Bindings.JsValue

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

let metric = (ax, event, feed: LiveEventTypes.feed, context: LiveEventTypes.metricContext) =>
  PostUi.metric(ax, event, dict{"feed": V.toUnknown(feed.url), "context": V.toUnknown(context)})

let useFeedUrl = (feed: LiveEventTypes.feed) => React.useMemo1(() =>
    // Validated in multiple places on the backend.
    UrlHelpers.isBskyCustomFeedUrl(feed.url)
      ? Bindings.Url.pathname(Bindings.Url.make(feed.url))
      : "/"
  , [feed.url])

let useImpression = (ax, feed, metricContext) =>
  Once.useCallOnce(Some(() => metric(ax, "liveEvents:feedBanner:seen", feed, metricContext)))(None)

let image = (layout: LiveEventTypes.layout) =>
  <Bindings.ExpoImage.Blurhash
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
  <Bindings.ExpoLinearGradient.Background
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
  <Bindings.ExpoLinearGradient.Background
    colors
    locations
    start={{x: 0., y: 0.}}
    end={{x: 1., y: 0.}}
    style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
  />
