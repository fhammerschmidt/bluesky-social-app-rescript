module Style = Bindings.NativeStyle
type props = {onGreen?: bool}

let make = React.component(({?onGreen}: props) => {
  let t = RescriptUi.useTheme()
  React.jsx(
    SvgIconDotGrid.\"DotGrid2x3_Stroke2_Corner0_Rounded",
    dict{
      "width": Bindings.JsValue.toUnknown(14.),
      "style": Bindings.JsValue.toUnknown(
        Style.Array([
          Style.Object(dict{"marginLeft": Bindings.JsValue.toUnknown(-2.)}),
          onGreen->Option.getOr(false)
            ? Style.Object(
                dict{
                  "color": Bindings.JsValue.toUnknown(t.palette->RescriptUi.white),
                  "opacity": Bindings.JsValue.toUnknown(0.7),
                },
              )
            : Style.Object(t.atoms->RescriptUi.textContrastLow),
        ]),
      ),
    },
  )
})

let \"DragHandle" = make
