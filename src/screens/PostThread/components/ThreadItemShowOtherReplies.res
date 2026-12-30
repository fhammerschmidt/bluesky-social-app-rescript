module Style = NativeStyle

type props = {onPress: unit => unit}

let \"ThreadItemShowOtherReplies" = React.component(({onPress}: props) => {
  let theme = RescriptUi.useTheme()
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let label = translate(Lingui.msgTag`Show more replies`)
  <ThreadNavigationUi.OtherRepliesButton
    onPress={() => {
      onPress()
      PostUi.metricEvent(analytics, MetricEvent.threadClickShowOtherReplies, {})->ignore
    }}
    label
  >
    {({hovered, pressed}) =>
      <NativeView
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.gapSm,
          RescriptUi.pyLg,
          RescriptUi.pxXl,
          RescriptUi.borderT,
          Style.Object(theme.atoms.border_contrast_low),
          Style.Object(hovered || pressed ? theme.atoms.bg_contrast_25 : theme.atoms.bg),
        ])}
      >
        <NativeView
          style={Style.Array([
            Style.Object(theme.atoms.bg_contrast_25),
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            Style.Object(
              dict{
                "width": JsValue.toUnknown(26),
                "height": JsValue.toUnknown(26),
                "borderRadius": JsValue.toUnknown(13),
                "marginRight": JsValue.toUnknown(4),
              },
            ),
          ])}
        >
          {React.jsx(
            SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded",
            dict{
              "size": JsValue.toUnknown("sm"),
              "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text_contrast_medium)),
            },
          )}
        </NativeView>
        <RescriptUi.Text
          style={Style.Array([
            Style.Object(theme.atoms.text_contrast_medium),
            RescriptUi.flex1,
            RescriptUi.leadingSnug,
          ])}
          numberOfLines=1.0
        >
          {React.string(label)}
        </RescriptUi.Text>
      </NativeView>}
  </ThreadNavigationUi.OtherRepliesButton>
})

let make = \"ThreadItemShowOtherReplies"
