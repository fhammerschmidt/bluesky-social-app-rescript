module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue

@react.component
let make = (~size=32.) => {
  let theme = RescriptUi.useTheme()
  let bg =
    RescriptUi.themeName(theme) == "light"
      ? RescriptUi.contrast25(theme.palette)
      : RescriptUi.contrast975(theme.palette)
  let fg =
    RescriptUi.themeName(theme) == "light"
      ? RescriptUi.contrast975(theme.palette)
      : RescriptUi.contrast25(theme.palette)
  <>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.roundedFull,
        Style.Object(
          dict{
            "backgroundColor": JsValue.toUnknown(bg),
            "shadowColor": JsValue.toUnknown("black"),
            "shadowRadius": JsValue.toUnknown(32),
            "shadowOpacity": JsValue.toUnknown(0.5),
            "elevation": JsValue.toUnknown(24),
            "width": JsValue.toUnknown(size + size / 1.5),
            "height": JsValue.toUnknown(size + size / 1.5),
            "opacity": JsValue.toUnknown(0.7),
          },
        ),
      ])}
    />
    {React.jsx(
      SvgIconPlay.\"Play_Filled_Corner0_Rounded",
      dict{
        "width": JsValue.toUnknown(size),
        "fill": JsValue.toUnknown(fg),
        "style": JsValue.toUnknown(RescriptUi.absolute),
      },
    )}
  </>
}

let \"PlayButtonIcon" = make
