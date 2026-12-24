module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {onPress: unit => unit, onDismiss: unit => unit}

let \"FollowersPromoBanner" = React.component(({onPress, onDismiss}: props) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let ax = PostUi.useAnalytics()
  let onSeen = React.useEffectEvent(() => PostUi.metric(ax, "invite:followersPromo:seen", dict{}))
  React.useEffect0(() => {
    onSeen()
    None
  })
  let handlePress = () => {
    PostUi.metric(ax, "invite:followersPromo:press", dict{})
    onPress()
  }
  let handleDismiss = () => {
    PostUi.metric(ax, "invite:followersPromo:dismiss", dict{})
    onDismiss()
  }
  <Bindings.NativeView style={Style.Array([RescriptUi.pxLg, RescriptUi.ptMd])}>
    {/* Keep the two pressables siblings for native Android touch handling. */}
    <Bindings.NativeView style={Style.Array([RescriptUi.relative])}>
      <Bindings.NativePressable.Pressed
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
              "height": Bindings.JsValue.toUnknown(80.),
              "borderRadius": Bindings.JsValue.toUnknown(16.),
              "backgroundColor": Bindings.JsValue.toUnknown(t.palette.primary_50),
              "paddingHorizontal": Bindings.JsValue.toUnknown(16.),
              "paddingVertical": Bindings.JsValue.toUnknown(16.),
              "opacity": Bindings.JsValue.toUnknown(pressed ? 0.85 : 1.),
            },
          ),
        ])}
      >
        <Bindings.ExpoImage.ContainAsset
          accessibilityIgnoresInvertColors=true
          source={Bindings.ExpoImage.requireAsset(
            "../../../../assets/images/invite_friends_promo_banner.webp",
          )}
          style={Style.Object(
            dict{
              "width": Bindings.JsValue.toUnknown(126.),
              "height": Bindings.JsValue.toUnknown(64.),
              "marginRight": Bindings.JsValue.toUnknown(16.),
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
                "color": Bindings.JsValue.toUnknown(RescriptUi.primary700(t.palette)),
                "lineHeight": Bindings.JsValue.toUnknown(19.5),
              },
            ),
          ])}
        >
          {React.string(l(Lingui.msgTag`Import contacts or invite your friends`))}
        </RescriptUi.Text>
      </Bindings.NativePressable.Pressed>
      <Bindings.NativePressable.Pressed
        accessibilityRole=#button
        accessibilityLabel={l(Lingui.msgTag`Dismiss`)}
        accessibilityHint={l(Lingui.msgTag`Hides the invite friends promo banner`)}
        onPress=handleDismiss
        hitSlop={12.}
        style={({pressed}) => Style.Array([
          Style.Object(
            dict{
              "position": Bindings.JsValue.toUnknown("absolute"),
              "top": Bindings.JsValue.toUnknown(8.),
              "right": Bindings.JsValue.toUnknown(8.),
              "padding": Bindings.JsValue.toUnknown(4.),
              "opacity": Bindings.JsValue.toUnknown(pressed ? 0.5 : 1.),
            },
          ),
        ])}
      >
        {React.jsx(
          SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
          dict{
            "width": Bindings.JsValue.toUnknown(12.),
            "height": Bindings.JsValue.toUnknown(12.),
            "fill": Bindings.JsValue.toUnknown(RescriptUi.contrast500(t.palette)),
          },
        )}
      </Bindings.NativePressable.Pressed>
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let make = \"FollowersPromoBanner"
