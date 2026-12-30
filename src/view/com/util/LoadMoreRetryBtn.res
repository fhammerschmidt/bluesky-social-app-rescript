module Style = NativeStyle

module LegacyButton = {
  type props = {
    @as("type") kind: [#"default-light"],
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/view/com/util/forms/LegacyFormButton") external make: React.component<props> = "Button"
}

let styles = NativeApi.StyleSheet.create({
  "loadMoreRetry": Style.Object(
    dict{
      "flexDirection": JsValue.toUnknown("row"),
      "gap": JsValue.toUnknown(14),
      "alignItems": JsValue.toUnknown("center"),
      "borderRadius": JsValue.toUnknown(0),
      "marginTop": JsValue.toUnknown(1),
      "paddingVertical": JsValue.toUnknown(12),
      "paddingHorizontal": JsValue.toUnknown(20),
    },
  ),
  "label": Style.Object(dict{"flex": JsValue.toUnknown(1)}),
})

type props = {label: string, onPress: unit => unit}

let \"LoadMoreRetryBtn" = React.component(({label, onPress}: props) => {
  let palette = ProfileSubpageHeaderUi.usePalette("default")
  <LegacyButton kind=#"default-light" onPress style={styles["loadMoreRetry"]}>
    {React.jsx(
      SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded",
      dict{
        "width": JsValue.toUnknown(18),
        "style": JsValue.toUnknown(palette.textLight),
      },
    )}
    <RescriptUi.LegacyText style={Style.Array([palette.textLight, styles["label"]])}>
      {React.string(label)}
    </RescriptUi.LegacyText>
  </LegacyButton>
})

let make = \"LoadMoreRetryBtn"
