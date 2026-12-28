module Style = NativeStyle
module Ui = RescriptUi
type options = {minimal: bool, isNative: bool}
type layout = {container: Style.t, button: Style.t}

let getComposeButtonLayout = ({minimal, isNative}: options): layout => {
  container: Style.Array(
    minimal ? [!isNative ? Ui.pxSm : Style.False, Ui.ptLg] : [Ui.flexRow, Ui.plMd, Ui.ptLg],
  ),
  button: Style.Array([
    Ui.roundedFull,
    minimal
      ? Style.Object(dict{"width": JsValue.toUnknown(48.), "height": JsValue.toUnknown(48.)})
      : Style.False,
    minimal && isNative
      ? Style.Object(
          dict{
            "paddingHorizontal": JsValue.toUnknown(0.),
            "paddingVertical": JsValue.toUnknown(0.),
          },
        )
      : Style.False,
  ]),
}
