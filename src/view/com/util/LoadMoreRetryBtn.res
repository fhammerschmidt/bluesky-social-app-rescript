module Style = Bindings.NativeStyle

module LegacyButton = {
  type props = {
    @as("type") kind: [#"default-light"],
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/view/com/util/forms/Button") external make: React.component<props> = "Button"
}

let styles = Bindings.NativeApi.StyleSheet.create({
  "loadMoreRetry": Style.Object(
    dict{
      "flexDirection": Bindings.JsValue.toUnknown("row"),
      "gap": Bindings.JsValue.toUnknown(14),
      "alignItems": Bindings.JsValue.toUnknown("center"),
      "borderRadius": Bindings.JsValue.toUnknown(0),
      "marginTop": Bindings.JsValue.toUnknown(1),
      "paddingVertical": Bindings.JsValue.toUnknown(12),
      "paddingHorizontal": Bindings.JsValue.toUnknown(20),
    },
  ),
  "label": Style.Object(dict{"flex": Bindings.JsValue.toUnknown(1)}),
})

type props = {label: string, onPress: unit => unit}

let \"LoadMoreRetryBtn" = React.component(({label, onPress}: props) => {
  let palette = ProfileSubpageHeaderUi.usePalette("default")
  <LegacyButton kind=#"default-light" onPress style={styles["loadMoreRetry"]}>
    {React.jsx(
      SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded",
      dict{
        "width": Bindings.JsValue.toUnknown(18),
        "style": Bindings.JsValue.toUnknown(palette.textLight),
      },
    )}
    <RescriptUi.LegacyText style={Style.Array([palette.textLight, styles["label"]])}>
      {React.string(label)}
    </RescriptUi.LegacyText>
  </LegacyButton>
})

let make = \"LoadMoreRetryBtn"
