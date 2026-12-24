module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui

let roundedStyles = Style.Array([RescriptUi.roundedMd, RescriptUi.curveContinuous])

let make = React.component(({feed, metricContext}: LiveEventCardUi.cardProps) => {
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let layout = feed.layouts.compact
  let overlayColor = layout.overlayColor
  let textColor = layout.textColor
  let url = LiveEventCardUi.useFeedUrl(feed)
  LiveEventCardUi.useImpression(ax, feed, metricContext)
  <LiveEventCardUi.Link
    to=url
    label={l(Lingui.msgTag`Live event happening now: ${Lingui.Text(feed.title)}`)}
    style={Style.Array([RescriptUi.wFull])}
    onPress={() => LiveEventCardUi.metric(ax, "liveEvents:feedBanner:click", feed, metricContext)}
  >
    {({hovered, pressed}) =>
      <Bindings.NativeView
        style={Style.Array([roundedStyles, RescriptUi.shadowMdAtom, RescriptUi.wFull])}
      >
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.alignStart,
            RescriptUi.overflowHidden,
            roundedStyles,
          ])}
        >
          {LiveEventCardUi.image(layout)}
          {LiveEventCardUi.hoverGradient(overlayColor, hovered, pressed)}
          <Bindings.NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.justifyEnd])}>
            {LiveEventCardUi.textGradient(
              [
                overlayColor,
                RescriptUi.alpha(overlayColor, 0.7),
                RescriptUi.alpha(overlayColor, 0.),
              ],
              [0., 0.8, 1.],
            )}
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.flex1,
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.gapXs,
                RescriptUi.z10,
                RescriptUi.pxLg,
                RescriptUi.pyMd,
              ])}
            >
              {React.jsx(
                SvgIconLive.\"Live_Stroke2_Corner0_Rounded",
                dict{"size": V.toUnknown("md"), "fill": V.toUnknown(textColor)},
              )}
              <RescriptUi.Text
                numberOfLines=1.
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.leadingSnug,
                  RescriptUi.fontBold,
                  RescriptUi.textLg,
                  RescriptUi.prXl,
                  Style.Object(dict{"color": V.toUnknown(textColor)}),
                ])}
              >
                {React.string(layout.title)}
              </RescriptUi.Text>
            </Bindings.NativeView>
          </Bindings.NativeView>
        </Bindings.NativeView>
      </Bindings.NativeView>}
  </LiveEventCardUi.Link>
})

let \"LiveEventFeedCardCompact" = make
