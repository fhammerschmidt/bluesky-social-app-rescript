module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui

// Absolutely positioned time indicator, with the original fractional remainder.
type props = {time: float, style?: Style.t}

let \"TimeIndicator" = React.component((props: props) => {
  let time = props.time
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  if JsValue.globalIsNaN(time) {
    React.null
  } else {
    let minutes = Math.floor(time / 60.)
    let seconds = Float.mod(time, 60.)->JsValue.toString->String.padStart(2, "0")
    // The global Number conversion and truthiness fallback match the original
    // plural operand, including zero and nonfinite numeric input.
    let number = JsValue.toNumberValue(JsValue.toUnknown(time))
    <Bindings.NativeView
      pointerEvents=#none
      accessibilityLabel={l(
        Lingui.msgTag`Time remaining: ${Lingui.Text(
          Lingui.pluralText(
            JsValue.isTruthy(number) ? number : 0.,
            {one: "# second", other: "# seconds"},
          ),
        )}`,
      )}
      accessibilityHint=""
      style={Style.Array([
        Style.Object(
          dict{
            "backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.5)"),
            "borderRadius": JsValue.toUnknown(6),
            "paddingHorizontal": JsValue.toUnknown(6),
            "paddingVertical": JsValue.toUnknown(3),
            "left": JsValue.toUnknown(6),
            "bottom": JsValue.toUnknown(6),
            "minHeight": JsValue.toUnknown(21),
          },
        ),
        RescriptUi.absolute,
        RescriptUi.justifyCenter,
        props.style->Option.getOr(Style.Undefined),
      ])}
    >
      <RescriptUi.Text
        style={Style.Array([
          Style.Object(
            dict{
              "color": JsValue.toUnknown(t.palette->RescriptUi.white),
              "fontSize": JsValue.toUnknown(12),
              "fontVariant": JsValue.toUnknown(["tabular-nums"]),
            },
          ),
          RescriptUi.fontSemiBold,
          Style.Object(dict{"lineHeight": JsValue.toUnknown(1.25)}),
        ])}
      >
        {React.string(JsValue.toString(minutes) ++ ":" ++ seconds)}
      </RescriptUi.Text>
    </Bindings.NativeView>
  }
})

let make = \"TimeIndicator"
