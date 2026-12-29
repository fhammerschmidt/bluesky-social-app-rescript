@unboxed
type position = Number(float) | Text(string)

type props = {top?: position, bottom?: position, left?: position, right?: position, inline?: bool}

// A small feature nudge, positioned absolutely unless inline.
@react.componentWithProps
let make = ({?top, ?bottom, ?left, ?right, ?inline}: props) => {
  let inline = inline->Option.getOr(false)
  let theme = RescriptUi.useTheme()
  let style = if inline {
    NativeStyle.False
  } else {
    NativeStyle.Array([
      RescriptUi.absolute,
      NativeStyle.Object(
        dict{
          "top": JsValue.toUnknown(top),
          "bottom": JsValue.toUnknown(bottom),
          "left": JsValue.toUnknown(left),
          "right": JsValue.toUnknown(right),
        },
      ),
    ])
  }
  <NativeView style>
    <NativeView
      style={NativeStyle.Array([
        RescriptUi.roundedFull,
        NativeStyle.Object(
          dict{
            "height": JsValue.toUnknown(8.),
            "width": JsValue.toUnknown(8.),
            "backgroundColor": JsValue.toUnknown(theme.palette.primary_500),
          },
        ),
      ])}
    />
  </NativeView>
}

let \"Dot" = make
