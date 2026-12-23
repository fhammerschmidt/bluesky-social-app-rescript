module Style = Bindings.NativeStyle
module Ui = RescriptUi
module View = Bindings.NativeView
module TextButton = InviteTextButtonUi
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui

let \"EditTextButton" = raw => {
  let children = raw->TextButton.children
  let style = raw->TextButton.style
  let onPress = raw->TextButton.onPress
  let props = RequestUi.rest(raw, ["children", "style", "onPress"])
  let t = Ui.useTheme()
  <View style={Style.Array([Ui.relative])}>
    {React.jsx(
      ConvoUi.rawButton,
      dict{
        "color": JsValue.toUnknown("secondary"),
        "style": JsValue.toUnknown(
          Style.Array([
            Ui.flex1,
            TextButton.justifyBetween,
            Ui.roundedFull,
            Ui.border,
            Style.Object(t.atoms.bg),
            Style.Object(t.atoms.border_contrast_low),
            style,
          ]),
        ),
        "onPress": JsValue.toUnknown(onPress),
        ...props,
        "children": JsValue.toUnknown(context =>
          <View
            style={Style.Array([
              Ui.flex1,
              Ui.flexRow,
              Ui.alignCenter,
              TextButton.justifyBetween,
              TextButton.plLg,
              Ui.prSm,
              Ui.pySm,
              Ui.gapSm,
            ])}
          >
            {TextButton.renderChildren(children, context)}
            <View
              style={Style.Array([
                Ui.roundedFull,
                Style.Object(t.atoms->TextButton.bgContrast50),
                Style.Object(
                  dict{
                    "paddingHorizontal": JsValue.toUnknown(10.),
                    "paddingVertical": JsValue.toUnknown(8.),
                  },
                ),
              ])}
            >
              <Ui.Text
                style={Style.Array([
                  Ui.textXs,
                  Ui.fontMedium,
                  Style.Object(t.atoms.text_contrast_high),
                ])}
              >
                {Lingui.trans(Lingui.msg({message: "Edit"}))}
              </Ui.Text>
            </View>
          </View>
        ),
      },
    )}
  </View>
}

let \"EditTextButton" = React.component(\"EditTextButton")
