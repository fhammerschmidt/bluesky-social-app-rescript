module Style = NativeStyle
type props = {onGreen?: bool}

let make = React.component(({?onGreen}: props) => {
  let t = RescriptUi.useTheme()
  React.jsx(
    SvgIconDotGrid.\"DotGrid2x3_Stroke2_Corner0_Rounded",
    dict{
      "width": JsValue.toUnknown(14.),
      "style": JsValue.toUnknown(
        Style.Array([
          Style.Object(dict{"marginLeft": JsValue.toUnknown(-2.)}),
          onGreen->Option.getOr(false)
            ? Style.Object(
                dict{
                  "color": JsValue.toUnknown(t.palette->RescriptUi.white),
                  "opacity": JsValue.toUnknown(0.7),
                },
              )
            : Style.Object(t.atoms->RescriptUi.textContrastLow),
        ]),
      ),
    },
  )
})

let \"DragHandle" = make
