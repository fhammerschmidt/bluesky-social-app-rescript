module Style = NativeStyle

let label = (names, interest: Interests.interest) => {
  let name = (interest :> string)
  switch Dict.get(names, name) {
  | Some(label) if JsValue.isTruthy(label) => label
  | _ => Capitalize.capitalize(name)
  }
}

type props = {interest: Interests.interest}

let \"InterestButton" = React.component(({interest}: props) => {
  let t = RescriptUi.useTheme()
  let names = Interests.useInterestsDisplayNames()
  let ctx = InterestsSettingsUi.useItemContext()
  let (hovered, selected, selectedHover, textSelected) = React.useMemo1(() => (
    Style.Array([
      Style.Object(
        dict{
          "backgroundColor": JsValue.toUnknown(
            RescriptUi.themeName(t) == "light"
              ? RescriptUi.contrast200(t.palette)
              : t.palette.contrast_50,
          ),
        },
      ),
    ]),
    Style.Array([
      Style.Object(dict{"backgroundColor": JsValue.toUnknown(RescriptUi.contrast900(t.palette))}),
    ]),
    Style.Array([
      Style.Object(dict{"backgroundColor": JsValue.toUnknown(RescriptUi.contrast800(t.palette))}),
    ]),
    Style.Array([
      Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.contrast100(t.palette))}),
    ]),
  ), [t])
  <NativeView
    style={Style.Array([
      Style.Object(
        dict{
          "backgroundColor": JsValue.toUnknown(RescriptUi.contrast100(t.palette)),
          "paddingVertical": JsValue.toUnknown(15),
        },
      ),
      RescriptUi.roundedFull,
      RescriptUi.px2xl,
      ctx.hovered ? hovered : Style.Object(dict{}),
      ctx.focused ? hovered : Style.Object(dict{}),
      ctx.pressed ? hovered : Style.Object(dict{}),
      ctx.selected ? selected : Style.Object(dict{}),
      ctx.selected && (ctx.hovered || ctx.focused || ctx.pressed)
        ? selectedHover
        : Style.Object(dict{}),
    ])}
  >
    <RescriptUi.Text
      style={Style.Array([
        Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.contrast900(t.palette))}),
        RescriptUi.fontSemiBold,
        RescriptUi.native(Style.Object(dict{"paddingTop": JsValue.toUnknown(2)})),
        ctx.selected ? textSelected : Style.Object(dict{}),
      ])}
    >
      {React.string(label(names, interest))}
    </RescriptUi.Text>
  </NativeView>
})

let make = \"InterestButton"
