module Style = NativeStyle

module LegacyText = {
  type props = {@as("type") kind: [#lg], style: Style.t, children: React.element}
  @module("#/view/com/util/text/Text") external make: React.component<props> = "Text"
}

let errorContainer = NativeApi.StyleSheet.create({
  "errorContainer": Style.Object(
    dict{
      "flexDirection": JsValue.toUnknown("row"),
      "alignItems": JsValue.toUnknown("center"),
      "gap": JsValue.toUnknown(4),
      "borderRadius": JsValue.toUnknown(8),
      "marginTop": JsValue.toUnknown(8),
      "paddingVertical": JsValue.toUnknown(14),
      "paddingHorizontal": JsValue.toUnknown(14),
      "borderWidth": JsValue.toUnknown(NativeApi.StyleSheet.value.hairlineWidth),
    },
  ),
})["errorContainer"]

type props = {children: React.element}

let \"PostPlaceholder" = React.component(({children}: props) => {
  let theme = RescriptUi.useTheme()
  let palette = ProfileSubpageHeaderUi.usePalette("default")
  <NativeView
    style={Style.Array([
      errorContainer,
      RescriptUi.border,
      Style.Object(theme.atoms.border_contrast_low),
    ])}
  >
    <LegacyIcons.InfoCircle size={NativeSvg.Number(18.0)} style=palette.text />
    <LegacyText kind=#lg style=palette.text>{children}</LegacyText>
  </NativeView>
})
