module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui

@react.component
let make = () => {
  let t = Ui.useTheme()
  <Ui.Text
    style={Style.Array([
      Ui.roundedFull,
      Ui.pxSm,
      Ui.textXs,
      Ui.fontSemiBold,
      Style.Object(
        dict{
          "backgroundColor": JsValue.toUnknown(t.palette.primary_100),
          "color": JsValue.toUnknown(t.palette.primary_600),
          "paddingTop": JsValue.toUnknown(3),
          "paddingBottom": JsValue.toUnknown(3),
        },
      ),
    ])}
  >
    {Lingui.trans(Lingui.msg({message: "Beta"}))}
  </Ui.Text>
}

let \"BetaTag" = make
