module U = ConversationSettingsUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module JsValue = Bindings.JsValue
type props = {label: string, style?: Style.t, pressableProps?: dict<unknown>}

let \"StatusBadge" = ({label, ?style, ?pressableProps}: props) => {
  let t = Ui.useTheme()
  let badgeStyle = Style.Array([
    U.roundedXs,
    Style.Object(t.atoms->ChatListItemUi.bgContrast50),
    Style.Object(
      dict{
        "paddingTop": JsValue.toUnknown(3.),
        "paddingBottom": JsValue.toUnknown(3.),
        "paddingLeft": JsValue.toUnknown(6.),
        "paddingRight": JsValue.toUnknown(6.),
      },
    ),
    style->Option.getOr(Style.Undefined),
  ])
  let labelText =
    <Ui.Text
      style={Style.Array([Ui.textSm, Ui.fontSemiBold, Style.Object(t.atoms.text_contrast_medium)])}
    >
      {React.string(label)}
    </Ui.Text>
  switch pressableProps {
  | Some(pressableProps) =>
    React.jsx(
      Bindings.NativePressable.raw,
      dict{
        "style": JsValue.toUnknown(badgeStyle),
        ...pressableProps,
        "children": JsValue.toUnknown(labelText),
      },
    )
  | None => <View style=badgeStyle>{labelText}</View>
  }
}

let \"StatusBadge" = React.component(\"StatusBadge")
