module Style = NativeStyle
module Lingui = Bindings.Lingui

type props = {onPress: unit => unit, onDismiss: unit => unit}

let \"FollowersPromoBanner" = React.component(({onPress, onDismiss}: props) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let ax = PostUi.useAnalytics()
  let onSeen = React.useEffectEvent(() =>
    PostUi.metricEvent(ax, MetricEvent.inviteFollowersPromoSeen, {})
  )
  React.useEffect0(() => {
    onSeen()
    None
  })
  let handlePress = () => {
    PostUi.metricEvent(ax, MetricEvent.inviteFollowersPromoPress, {})
    onPress()
  }
  let handleDismiss = () => {
    PostUi.metricEvent(ax, MetricEvent.inviteFollowersPromoDismiss, {})
    onDismiss()
  }
  <NativeView style={Style.Array([RescriptUi.pxLg, RescriptUi.ptMd])}>
    {/* Keep the two pressables siblings for native Android touch handling. */}
    <NativeView style={Style.Array([RescriptUi.relative])}>
      <NativePressable.Pressed
        accessibilityRole=#button
        accessibilityLabel={l(Lingui.msgTag`Find and invite friends`)}
        accessibilityHint={l(Lingui.msgTag`Opens the find and invite friends settings`)}
        onPress=handlePress
        style={({pressed}) => Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.wFull,
          Style.Object(
            dict{
              "height": JsValue.toUnknown(80.),
              "borderRadius": JsValue.toUnknown(16.),
              "backgroundColor": JsValue.toUnknown(t.palette.primary_50),
              "paddingHorizontal": JsValue.toUnknown(16.),
              "paddingVertical": JsValue.toUnknown(16.),
              "opacity": JsValue.toUnknown(pressed ? 0.85 : 1.),
            },
          ),
        ])}
      >
        <ExpoImage.ContainAsset
          accessibilityIgnoresInvertColors=true
          source={ExpoImage.requireAsset(
            "../../../../assets/images/invite_friends_promo_banner.webp",
          )}
          style={Style.Object(
            dict{
              "width": JsValue.toUnknown(126.),
              "height": JsValue.toUnknown(64.),
              "marginRight": JsValue.toUnknown(16.),
            },
          )}
          contentFit=#contain
        />
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.textMd,
            RescriptUi.fontBold,
            Style.Object(
              dict{
                "color": JsValue.toUnknown(RescriptUi.primary700(t.palette)),
                "lineHeight": JsValue.toUnknown(19.5),
              },
            ),
          ])}
        >
          {React.string(l(Lingui.msgTag`Import contacts or invite your friends`))}
        </RescriptUi.Text>
      </NativePressable.Pressed>
      <NativePressable.Pressed
        accessibilityRole=#button
        accessibilityLabel={l(Lingui.msgTag`Dismiss`)}
        accessibilityHint={l(Lingui.msgTag`Hides the invite friends promo banner`)}
        onPress=handleDismiss
        hitSlop={12.}
        style={({pressed}) => Style.Array([
          Style.Object(
            dict{
              "position": JsValue.toUnknown("absolute"),
              "top": JsValue.toUnknown(8.),
              "right": JsValue.toUnknown(8.),
              "padding": JsValue.toUnknown(4.),
              "opacity": JsValue.toUnknown(pressed ? 0.5 : 1.),
            },
          ),
        ])}
      >
        {React.jsx(
          SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
          dict{
            "width": JsValue.toUnknown(12.),
            "height": JsValue.toUnknown(12.),
            "fill": JsValue.toUnknown(RescriptUi.contrast500(t.palette)),
          },
        )}
      </NativePressable.Pressed>
    </NativeView>
  </NativeView>
})

let make = \"FollowersPromoBanner"
