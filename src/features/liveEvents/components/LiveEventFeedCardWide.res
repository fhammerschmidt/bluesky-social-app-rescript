module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui

let roundedStyles = Style.Array([RescriptUi.roundedLg, RescriptUi.curveContinuous])

let make = React.component(({feed, metricContext}: LiveEventCardUi.cardProps) => {
  let ax = PostUi.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let {gtPhone} = LiveEventCardUi.useBreakpoints()
  let layout = feed.layouts.wide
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
            RescriptUi.alignStart,
            roundedStyles,
            RescriptUi.overflowHidden,
            Style.Object(dict{"aspectRatio": V.toUnknown(gtPhone ? 576. /. 144. : 369. /. 100.)}),
          ])}
        >
          {LiveEventCardUi.image(layout)}
          {LiveEventCardUi.hoverGradient(overlayColor, hovered, pressed)}
          <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.justifyEnd])}>
            {LiveEventCardUi.textGradient(
              [overlayColor, RescriptUi.alpha(overlayColor, 0.)],
              [0., 1.],
            )}
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.z10,
                gtPhone
                  ? Style.Array([RescriptUi.plXl, RescriptUi.pbLg])
                  : Style.Array([RescriptUi.plLg, RescriptUi.pbMd]),
                Style.Object(dict{"paddingRight": V.toUnknown(64.)}),
              ])}
            >
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.leadingSnug,
                  gtPhone ? RescriptUi.textXs : RescriptUi.text2Xs,
                  Style.Object(dict{"color": V.toUnknown(textColor), "opacity": V.toUnknown(0.8)}),
                ])}
              >
                {React.string(
                  feed.preview ? l(Lingui.msgTag`Preview`) : l(Lingui.msgTag`Happening now`),
                )}
              </RescriptUi.Text>
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.leadingSnug,
                  RescriptUi.fontBold,
                  gtPhone ? RescriptUi.text3Xl : RescriptUi.textLg,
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

let \"LiveEventFeedCardWide" = make
