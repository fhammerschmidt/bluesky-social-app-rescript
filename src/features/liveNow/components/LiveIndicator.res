module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui

type props = {size?: [#tiny | #small | #large], style?: Style.t}

let make = React.component(({?size, ?style}: props) => {
  let t = RescriptUi.useTheme()
  let size = (size->Option.getOr(#small) :> string)
  let fontSize = switch size {
  | "tiny" =>
    Style.Object(
      dict{"fontSize": V.toUnknown(7.), "letterSpacing": V.toUnknown(RescriptUi.tracking)},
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
      Style.Object(dict{"bottom": V.toUnknown(size == "large" ? -8. : -5.)}),
      style->Option.getOr(Style.Undefined),
    ])}
  >
    <Bindings.NativeView
      style={Style.Object(
        dict{
          "backgroundColor": V.toUnknown(t.palette->RescriptUi.negative500),
          "paddingVertical": V.toUnknown(size == "large" ? 2. : 1.),
          "paddingHorizontal": V.toUnknown(size == "large" ? 4. : 3.),
          "borderRadius": V.toUnknown(size == "large" ? 5. : RescriptUi.borderRadiusXs),
        },
      )}
    >
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textCenter,
          RescriptUi.fontSemiBold,
          fontSize,
          Style.Object(dict{"color": V.toUnknown(t.palette->RescriptUi.white)}),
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
