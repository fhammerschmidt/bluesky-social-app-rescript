module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {size?: [#tiny | #small | #large], style?: Style.t}

let make = React.component(({?size, ?style}: props) => {
  let t = RescriptUi.useTheme()
  let size = (size->Option.getOr(#small) :> string)
  let fontSize = switch size {
  | "tiny" =>
    Style.Object(
      dict{
        "fontSize": Bindings.JsValue.toUnknown(7.),
        "letterSpacing": Bindings.JsValue.toUnknown(RescriptUi.tracking),
      },
    )
  | "small" => RescriptUi.text2Xs
  | "large" => RescriptUi.textXs
  | _ => Style.Undefined
  }
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.absolute,
      RescriptUi.wFull,
      RescriptUi.alignCenter,
      RescriptUi.pointerEventsNone,
      Style.Object(dict{"bottom": Bindings.JsValue.toUnknown(size == "large" ? -8. : -5.)}),
      style->Option.getOr(Style.Undefined),
    ])}
  >
    <Bindings.NativeView
      style={Style.Object(
        dict{
          "backgroundColor": Bindings.JsValue.toUnknown(t.palette->RescriptUi.negative500),
          "paddingVertical": Bindings.JsValue.toUnknown(size == "large" ? 2. : 1.),
          "paddingHorizontal": Bindings.JsValue.toUnknown(size == "large" ? 4. : 3.),
          "borderRadius": Bindings.JsValue.toUnknown(
            size == "large" ? 5. : RescriptUi.borderRadiusXs,
          ),
        },
      )}
    >
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textCenter,
          RescriptUi.fontSemiBold,
          fontSize,
          Style.Object(dict{"color": Bindings.JsValue.toUnknown(t.palette->RescriptUi.white)}),
        ])}
      >
        {Lingui.trans(
          Lingui.msg({
            message: "LIVE",
            comment: "Live status indicator on avatar. Should be extremely short, not much space for more than 4 characters",
          }),
        )}
      </RescriptUi.Text>
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let \"LiveIndicator" = make
